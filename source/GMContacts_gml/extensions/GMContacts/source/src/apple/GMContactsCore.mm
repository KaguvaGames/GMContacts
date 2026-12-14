// GMContacts on iOS and macOS: the Contacts framework (and ContactsUI's picker on iOS).
//
// Threads: the contacts_* entry points run on the game thread. They only check their arguments and queue the work:
// address book reads and writes run on one serial queue (g_io), dialogs and the picker on the main queue. Callbacks
// go through gm::wire::GMFunction::call, which is thread-safe and delivers on the next frame on the game thread.
// Every callback is copied out of shared state under g_mutex and called outside it.
//
// Privacy: nothing here logs or stores contact data. NSLog lines carry counts and error texts only.

#import "GMContactsCore.h"

#import <Foundation/Foundation.h>
#import <Contacts/Contacts.h>
#import <ImageIO/ImageIO.h>
#import <CoreGraphics/CoreGraphics.h>
#if TARGET_OS_IOS
#import <UIKit/UIKit.h>
#import <ContactsUI/ContactsUI.h>
extern UIViewController *g_controller;
#else
#import <AppKit/AppKit.h>
#endif

#include <algorithm>
#include <cstring>
#include <map>
#include <memory>
#include <mutex>
#include <vector>

using namespace gm_structs;
using namespace gm_enums;
using gm::wire::GMFunction;

namespace
{
    // ContactsError
    constexpr std::int32_t kOk = 0, kUnsupported = -1, kPermissionDenied = -2, kBusy = -3, kNotFound = -4,
                           kInvalidArgument = -5, kCancelled = -6, kNoActivity = -7, kFailed = -8,
                           kWriteDisabled = -9, kInvalidHandle = -10, kMissingUsage = -11;
    // ContactsPermission
    constexpr std::int32_t kPermNotDetermined = 0, kPermDenied = 1, kPermRestricted = 2, kPermLimited = 3,
                           kPermFull = 4;
    // ContactsField
    constexpr std::int32_t F_NAMES = 1, F_PHONES = 2, F_EMAILS = 4, F_ADDRESSES = 8, F_ORGANIZATION = 16,
                           F_BIRTHDAY = 32, F_NOTE = 64, F_URLS = 128, F_THUMBNAIL = 256, F_DEFAULT = 7,
                           F_ALL = 511;
    constexpr std::int32_t kMaxLimit = 500;
    constexpr size_t kMaxImages = 1024;
    constexpr int kMaxFullPhotoSide = 1024;

    struct Image
    {
        int width = 0, height = 0;
        std::vector<std::uint8_t> rgba;
    };

    std::mutex g_mutex;                    // guards everything below
    std::string g_last_error;
    GMFunction g_pending_permission;
    GMFunction g_pending_pick;
    GMFunction g_watch;
    std::int32_t g_last_seen_permission = -100;
    id g_store_observer = nil;
    id g_active_observer = nil;
    bool g_change_scheduled = false;
    std::map<std::int32_t, std::shared_ptr<Image>> g_images;
    std::int32_t g_next_image = 1;
#if TARGET_OS_IOS
    id g_picker_delegate = nil;            // kept alive while the picker is open
#endif

    dispatch_queue_t io_queue()
    {
        static dispatch_queue_t q = dispatch_queue_create("com.gmcontacts.io", DISPATCH_QUEUE_SERIAL);
        return q;
    }

    std::int32_t fail(std::int32_t error, const std::string& message)
    {
        {
            std::lock_guard<std::mutex> lock(g_mutex);
            g_last_error = message;
        }
        NSLog(@"GMContacts: %s", message.c_str());
        return error;
    }

    std::string last_error_copy()
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        return g_last_error;
    }

    std::string S(NSString* s)
    {
        if (s == nil) return std::string();
        const char* u = s.UTF8String;
        return u ? std::string(u) : std::string();
    }

    NSString* NS(std::string_view v)
    {
        NSString* s = [[NSString alloc] initWithBytes:v.data() length:v.size() encoding:NSUTF8StringEncoding];
        return s ? s : @"";
    }

    template <typename T>
    void call_once(GMFunction cb, const T& payload)
    {
        if (cb) cb.call(payload);
    }

    ContactsResult result_error(std::int32_t error, const std::string& message)
    {
        ContactsResult r{};
        r.success = false; r.error = error; r.message = message; r.cancelled = error == kCancelled;
        return r;
    }

    ContactsPermissionResult perm_result(std::int32_t error, const std::string& message, std::int32_t permission)
    {
        ContactsPermissionResult r{};
        r.success = error == kOk; r.error = error; r.message = message; r.permission = permission;
        return r;
    }

    ContactsImageResult image_error(std::int32_t error, const std::string& message)
    {
        ContactsImageResult r{};
        r.success = false; r.error = error; r.message = message;
        return r;
    }

    ContactsWriteResult write_result(std::int32_t error, const std::string& message, const std::string& id)
    {
        ContactsWriteResult r{};
        r.success = error == kOk; r.error = error; r.message = message; r.id = id;
        return r;
    }

    bool plist_flag(NSString* key)
    {
        id v = [[NSBundle mainBundle] objectForInfoDictionaryKey:key];
        return [v respondsToSelector:@selector(boolValue)] && [v boolValue];
    }

    bool has_usage_description()
    {
        id v = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"NSContactsUsageDescription"];
        return [v isKindOfClass:[NSString class]] && [(NSString*)v length] > 0;
    }

    bool notes_enabled() { return plist_flag(@"GMContactsNotesEnabled"); }

    std::int32_t current_permission()
    {
        CNAuthorizationStatus st = [CNContactStore authorizationStatusForEntityType:CNEntityTypeContacts];
        switch ((NSInteger)st)
        {
            case 0: return kPermNotDetermined;   // CNAuthorizationStatusNotDetermined
            case 1: return kPermRestricted;      // CNAuthorizationStatusRestricted
            case 2: return kPermDenied;          // CNAuthorizationStatusDenied
            case 3: return kPermFull;            // CNAuthorizationStatusAuthorized
            case 4: return kPermLimited;         // CNAuthorizationStatusLimited (iOS 18)
            default: return kPermDenied;
        }
    }

    bool can_read(std::int32_t perm) { return perm == kPermFull || perm == kPermLimited; }

    // ---------------------------------------------------------------------------------------------------------------
    // Labels, dates
    // ---------------------------------------------------------------------------------------------------------------

    std::string label_out(NSString* label)
    {
        if (label == nil || label.length == 0) return "other";
        if ([label isEqualToString:CNLabelHome]) return "home";
        if ([label isEqualToString:CNLabelWork]) return "work";
        if ([label isEqualToString:CNLabelOther]) return "other";
        if ([label isEqualToString:CNLabelPhoneNumberMobile]) return "mobile";
        if ([label isEqualToString:CNLabelPhoneNumberiPhone]) return "iphone";
        if ([label isEqualToString:CNLabelPhoneNumberMain]) return "main";
        if ([label isEqualToString:CNLabelPhoneNumberHomeFax]) return "fax_home";
        if ([label isEqualToString:CNLabelPhoneNumberWorkFax]) return "fax_work";
        if ([label isEqualToString:CNLabelPhoneNumberPager]) return "pager";
        if ([label isEqualToString:CNLabelEmailiCloud]) return "icloud";
        if ([label hasPrefix:@"_$!<"]) return S([CNLabeledValue localizedStringForLabel:label]);
        return S(label);   // the user's own label
    }

    NSString* label_in(const std::string& label, bool phone)
    {
        if (label.empty() || label == "other") return CNLabelOther;
        if (label == "home") return CNLabelHome;
        if (label == "work") return CNLabelWork;
        if (label == "icloud") return CNLabelEmailiCloud;
        if (phone)
        {
            if (label == "mobile") return CNLabelPhoneNumberMobile;
            if (label == "iphone") return CNLabelPhoneNumberiPhone;
            if (label == "main") return CNLabelPhoneNumberMain;
            if (label == "fax_home") return CNLabelPhoneNumberHomeFax;
            if (label == "fax_work") return CNLabelPhoneNumberWorkFax;
            if (label == "pager") return CNLabelPhoneNumberPager;
        }
        return NS(label);
    }

    std::string birthday_out(NSDateComponents* d)
    {
        if (d == nil || d.month == NSDateComponentUndefined || d.day == NSDateComponentUndefined) return "";
        char buf[16];
        if (d.year == NSDateComponentUndefined || d.year <= 0)
            snprintf(buf, sizeof buf, "--%02ld-%02ld", (long)d.month, (long)d.day);
        else
            snprintf(buf, sizeof buf, "%04ld-%02ld-%02ld", (long)d.year, (long)d.month, (long)d.day);
        return buf;
    }

    // "YYYY-MM-DD" / "--MM-DD" -> components; nil when malformed
    NSDateComponents* birthday_in(const std::string& s)
    {
        int y = 0, m = 0, d = 0;
        NSDateComponents* c = [[NSDateComponents alloc] init];
        if (s.size() == 10 && sscanf(s.c_str(), "%4d-%2d-%2d", &y, &m, &d) == 3 && s[4] == '-' && s[7] == '-')
            c.year = y;
        else if (s.size() == 7 && s[0] == '-' && s[1] == '-' && sscanf(s.c_str() + 2, "%2d-%2d", &m, &d) == 2)
            ;
        else
            return nil;
        if (m < 1 || m > 12 || d < 1 || d > 31) return nil;
        c.month = m; c.day = d;
        return c;
    }

    bool birthday_ok(const std::optional<std::string>& b)
    {
        return !b.has_value() || b->empty() || birthday_in(*b) != nil;
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Images
    // ---------------------------------------------------------------------------------------------------------------

    std::shared_ptr<Image> decode(NSData* data, int max_side)
    {
        if (data == nil || data.length == 0) return nullptr;
        CGImageSourceRef src = CGImageSourceCreateWithData((__bridge CFDataRef)data, nullptr);
        if (!src) return nullptr;
        CGImageRef img = nullptr;
        if (max_side > 0)
        {
            NSDictionary* opts = @{ (id)kCGImageSourceCreateThumbnailFromImageAlways : @YES,
                                    (id)kCGImageSourceCreateThumbnailWithTransform : @YES,
                                    (id)kCGImageSourceThumbnailMaxPixelSize : @(max_side) };
            img = CGImageSourceCreateThumbnailAtIndex(src, 0, (__bridge CFDictionaryRef)opts);
        }
        else
        {
            img = CGImageSourceCreateImageAtIndex(src, 0, nullptr);
        }
        CFRelease(src);
        if (!img) return nullptr;
        auto out = std::make_shared<Image>();
        out->width = (int)CGImageGetWidth(img);
        out->height = (int)CGImageGetHeight(img);
        if (out->width <= 0 || out->height <= 0 || out->width > 8192 || out->height > 8192)
        {
            CGImageRelease(img);
            return nullptr;
        }
        out->rgba.assign((size_t)out->width * out->height * 4, 0);
        CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
        CGContextRef ctx = CGBitmapContextCreate(out->rgba.data(), out->width, out->height, 8, out->width * 4, cs,
                                                 kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
        CGColorSpaceRelease(cs);
        if (!ctx)
        {
            CGImageRelease(img);
            return nullptr;
        }
        // Row 0 of the bitmap is the top of the picture, as buffer_set_surface expects
        CGContextDrawImage(ctx, CGRectMake(0, 0, out->width, out->height), img);
        CGContextRelease(ctx);
        CGImageRelease(img);
        return out;
    }

    std::int32_t store_image(const std::shared_ptr<Image>& img)
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        if (g_images.size() >= kMaxImages)
        {
            g_last_error = "More than 1024 contact images are held: free them with contacts_image_free";
            return 0;
        }
        std::int32_t h = g_next_image++;
        g_images[h] = img;
        return h;
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Reading
    // ---------------------------------------------------------------------------------------------------------------

    NSArray* keys_for(std::int32_t fields)
    {
        NSMutableArray* keys = [NSMutableArray arrayWithObjects:CNContactIdentifierKey, CNContactImageDataAvailableKey,
                                CNContactOrganizationNameKey, CNContactEmailAddressesKey, CNContactPhoneNumbersKey, nil];
        [keys addObject:[CNContactFormatter descriptorForRequiredKeysForStyle:CNContactFormatterStyleFullName]];
        if (fields & F_NAMES)
            [keys addObjectsFromArray:@[ CNContactGivenNameKey, CNContactMiddleNameKey, CNContactFamilyNameKey,
                                         CNContactNamePrefixKey, CNContactNameSuffixKey, CNContactNicknameKey ]];
        if (fields & F_ADDRESSES) [keys addObject:CNContactPostalAddressesKey];
        if (fields & F_ORGANIZATION) [keys addObject:CNContactJobTitleKey];
        if (fields & F_BIRTHDAY) [keys addObject:CNContactBirthdayKey];
        if ((fields & F_NOTE) && notes_enabled()) [keys addObject:CNContactNoteKey];
        if (fields & F_URLS) [keys addObject:CNContactUrlAddressesKey];
        if (fields & F_THUMBNAIL) [keys addObject:CNContactThumbnailImageDataKey];
        return keys;
    }

    std::string display_name(CNContact* c)
    {
        NSString* n = nil;
        @try { n = [CNContactFormatter stringFromContact:c style:CNContactFormatterStyleFullName]; }
        @catch (NSException*) { n = nil; }
        if (n.length == 0 && [c isKeyAvailable:CNContactOrganizationNameKey]) n = c.organizationName;
        if (n.length == 0 && [c isKeyAvailable:CNContactEmailAddressesKey] && c.emailAddresses.count > 0)
            n = (NSString*)c.emailAddresses.firstObject.value;
        if (n.length == 0 && [c isKeyAvailable:CNContactPhoneNumbersKey] && c.phoneNumbers.count > 0)
            n = c.phoneNumbers.firstObject.value.stringValue;
        return S(n);
    }

    Contact to_contact(CNContact* c, std::int32_t fields)
    {
        Contact out{};
        out.id = S(c.identifier);
        out.display_name = display_name(c);
        out.has_thumbnail = [c isKeyAvailable:CNContactImageDataAvailableKey] && c.imageDataAvailable;
        out.thumbnail = 0;
        if ((fields & F_NAMES) && [c isKeyAvailable:CNContactGivenNameKey])
        {
            out.given_name = S(c.givenName);
            out.middle_name = S(c.middleName);
            out.family_name = S(c.familyName);
            out.name_prefix = S(c.namePrefix);
            out.name_suffix = S(c.nameSuffix);
            out.nickname = S(c.nickname);
        }
        if ((fields & F_PHONES) && [c isKeyAvailable:CNContactPhoneNumbersKey])
            for (CNLabeledValue<CNPhoneNumber*>* lv in c.phoneNumbers)
                out.phones.push_back({ label_out(lv.label), S(lv.value.stringValue) });
        if ((fields & F_EMAILS) && [c isKeyAvailable:CNContactEmailAddressesKey])
            for (CNLabeledValue<NSString*>* lv in c.emailAddresses)
                out.emails.push_back({ label_out(lv.label), S(lv.value) });
        if ((fields & F_ADDRESSES) && [c isKeyAvailable:CNContactPostalAddressesKey])
            for (CNLabeledValue<CNPostalAddress*>* lv in c.postalAddresses)
            {
                CNPostalAddress* a = lv.value;
                NSString* f = [CNPostalAddressFormatter stringFromPostalAddress:a style:CNPostalAddressFormatterStyleMailingAddress];
                out.addresses.push_back({ label_out(lv.label), S(a.street), S(a.city), S(a.state), S(a.postalCode),
                                          S(a.country), S([f stringByReplacingOccurrencesOfString:@"\n" withString:@", "]) });
            }
        if (fields & F_ORGANIZATION)
        {
            if ([c isKeyAvailable:CNContactOrganizationNameKey]) out.organization = S(c.organizationName);
            if ([c isKeyAvailable:CNContactJobTitleKey]) out.job_title = S(c.jobTitle);
        }
        if ((fields & F_BIRTHDAY) && [c isKeyAvailable:CNContactBirthdayKey]) out.birthday = birthday_out(c.birthday);
        if ((fields & F_NOTE) && [c isKeyAvailable:CNContactNoteKey]) out.note = S(c.note);
        if ((fields & F_URLS) && [c isKeyAvailable:CNContactUrlAddressesKey])
            for (CNLabeledValue<NSString*>* lv in c.urlAddresses) out.urls.push_back(S(lv.value));
        if ((fields & F_THUMBNAIL) && [c isKeyAvailable:CNContactThumbnailImageDataKey] && c.thumbnailImageData)
        {
            auto img = decode(c.thumbnailImageData, 0);
            if (img) out.thumbnail = store_image(img);
        }
        return out;
    }

    NSArray* sort_keys()
    {
        return @[ [CNContact descriptorForAllComparatorKeys], CNContactIdentifierKey ];
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Watch
    // ---------------------------------------------------------------------------------------------------------------

    void send_change(ContactsChangeType type)
    {
        GMFunction cb;
        {
            std::lock_guard<std::mutex> lock(g_mutex);
            cb = g_watch;
        }
        if (!cb) return;
        ContactsChangeEvent ev{};
        ev.type = type;
        ev.permission = current_permission();
        cb.call(ev);
    }

    void on_store_changed()
    {
        {
            std::lock_guard<std::mutex> lock(g_mutex);
            if (g_change_scheduled) return;   // one save sends several notifications: report once per half second
            g_change_scheduled = true;
        }
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 500 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
            {
                std::lock_guard<std::mutex> lock(g_mutex);
                g_change_scheduled = false;
            }
            send_change(ContactsChangeType::StoreChanged);
        });
    }

    void on_app_active()
    {
        std::int32_t now = current_permission();
        bool changed;
        {
            std::lock_guard<std::mutex> lock(g_mutex);
            changed = g_watch && g_last_seen_permission != -100 && g_last_seen_permission != now;
            g_last_seen_permission = now;
        }
        if (changed) send_change(ContactsChangeType::PermissionChanged);
    }

    void remove_observers_locked()
    {
        if (g_store_observer) [[NSNotificationCenter defaultCenter] removeObserver:g_store_observer];
        if (g_active_observer) [[NSNotificationCenter defaultCenter] removeObserver:g_active_observer];
        g_store_observer = nil;
        g_active_observer = nil;
    }
}

#if TARGET_OS_IOS
// -------------------------------------------------------------------------------------------------------------------
// iOS contact picker delegates. Implementing didSelectContacts: turns on multiple selection, so there is one class
// for each mode.
// -------------------------------------------------------------------------------------------------------------------

@interface GMContactsPickerDelegate : NSObject <CNContactPickerDelegate>
@property(nonatomic, assign) std::int32_t fields;
- (void)finishWith:(NSArray<CNContact*>*)contacts;
@end

@implementation GMContactsPickerDelegate
- (void)finishWith:(NSArray<CNContact*>*)contacts
{
    GMFunction cb;
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        cb = g_pending_pick;
        g_pending_pick = nullptr;
        g_picker_delegate = nil;
    }
    if (!cb) return;
    if (contacts == nil)
    {
        std::int32_t e = fail(kCancelled, "The user closed the contact picker");
        call_once(cb, result_error(e, last_error_copy()));
        return;
    }
    std::int32_t fields = self.fields;
    dispatch_async(io_queue(), ^{
        ContactsResult r{};
        r.success = true; r.error = kOk; r.cancelled = false; r.offset = 0; r.has_more = false;
        for (CNContact* c in contacts) r.contacts.push_back(to_contact(c, fields));
        r.total = (std::int32_t)r.contacts.size();
        call_once(cb, r);
    });
}
- (void)contactPickerDidCancel:(CNContactPickerViewController*)picker
{
    [self finishWith:nil];
}
@end

@interface GMContactsSinglePickerDelegate : GMContactsPickerDelegate
@end
@implementation GMContactsSinglePickerDelegate
- (void)contactPicker:(CNContactPickerViewController*)picker didSelectContact:(CNContact*)contact
{
    [self finishWith:(contact ? @[ contact ] : @[])];
}
@end

@interface GMContactsMultiPickerDelegate : GMContactsPickerDelegate
@end
@implementation GMContactsMultiPickerDelegate
- (void)contactPicker:(CNContactPickerViewController*)picker didSelectContacts:(NSArray<CNContact*>*)contacts
{
    [self finishWith:(contacts ? contacts : @[])];
}
@end
#endif

namespace gmcontacts
{
    std::string version()
    {
#if TARGET_OS_IOS
        return "GMContacts 1.0.0 (ios)";
#else
        return "GMContacts 1.0.0 (macos)";
#endif
    }

    std::string last_error() { return last_error_copy(); }

    void shutdown()
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        g_pending_permission = nullptr;
        g_pending_pick = nullptr;
        g_watch = nullptr;
        remove_observers_locked();
        g_images.clear();
    }

    bool is_supported() { return true; }

    bool picker_is_supported()
    {
#if TARGET_OS_IOS
        return true;
#else
        return false;
#endif
    }

    bool write_is_enabled() { return plist_flag(@"GMContactsWriteEnabled"); }

    std::int32_t get_permission(ContactsAccess) { return current_permission(); }

    std::int32_t request_permission(ContactsAccess access, const GMFunction& callback)
    {
        if (!has_usage_description())
        {
            std::int32_t e = fail(kMissingUsage, "NSContactsUsageDescription is missing from Info.plist: the system would close the game");
            call_once(callback, perm_result(e, last_error_copy(), current_permission()));
            return e;
        }
        if (access == ContactsAccess::ReadWrite && !write_is_enabled())
        {
            std::int32_t e = fail(kWriteDisabled, "Writing is off: turn on the GMContacts option \"Enable writing\" (Info.plist GMContactsWriteEnabled)");
            call_once(callback, perm_result(e, last_error_copy(), current_permission()));
            return e;
        }
        std::int32_t now = current_permission();
        if (now != kPermNotDetermined)
        {
            call_once(callback, perm_result(kOk, "", now));
            return kOk;
        }
        {
            std::lock_guard<std::mutex> lock(g_mutex);
            if (g_pending_permission)
            {
                g_last_error = "A permission request is already open";
                call_once(callback, perm_result(kBusy, g_last_error, now));
                return kBusy;
            }
            g_pending_permission = callback;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            CNContactStore* store = [[CNContactStore alloc] init];
            [store requestAccessForEntityType:CNEntityTypeContacts completionHandler:^(BOOL granted, NSError* error) {
                GMFunction cb;
                {
                    std::lock_guard<std::mutex> lock(g_mutex);
                    cb = g_pending_permission;
                    g_pending_permission = nullptr;
                }
                std::int32_t perm = current_permission();
                {
                    std::lock_guard<std::mutex> lock(g_mutex);
                    g_last_seen_permission = perm;
                }
                // A "no" is an answer, not a failure: success = true, permission = Denied
                if (!granted && error != nil && perm == kPermNotDetermined)
                {
                    std::int32_t e = fail(kFailed, "requestAccess failed: " + S(error.localizedDescription));
                    call_once(cb, perm_result(e, last_error_copy(), perm));
                    return;
                }
                call_once(cb, perm_result(kOk, "", perm));
            }];
        });
        return kOk;
    }

    std::int32_t manage_limited_access(const GMFunction& callback)
    {
        // iOS 18's ContactAccessPicker is SwiftUI only; this build has no Swift. contacts_open_settings opens the
        // page where the user changes which contacts are shared.
        std::int32_t e = fail(kUnsupported, "contacts_manage_limited_access is not available in this version: use contacts_open_settings");
        call_once(callback, perm_result(e, last_error_copy(), current_permission()));
        return e;
    }

    std::int32_t open_settings()
    {
        dispatch_async(dispatch_get_main_queue(), ^{
#if TARGET_OS_IOS
            NSURL* url = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
            if (url) [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
#else
            NSURL* url = [NSURL URLWithString:@"x-apple.systempreferences:com.apple.preference.security?Privacy_Contacts"];
            if (url) [[NSWorkspace sharedWorkspace] openURL:url];
#endif
        });
        return kOk;
    }

    std::int32_t pick(std::int32_t fields, bool multiple, const GMFunction& callback)
    {
        if ((fields & ~F_ALL) != 0)
        {
            std::int32_t e = fail(kInvalidArgument, "contacts_pick: fields must be ContactsField flags");
            call_once(callback, result_error(e, last_error_copy()));
            return e;
        }
#if TARGET_OS_IOS
        if (g_controller == nil)
        {
            std::int32_t e = fail(kNoActivity, "The game's view controller is not available yet");
            call_once(callback, result_error(e, last_error_copy()));
            return e;
        }
        {
            std::lock_guard<std::mutex> lock(g_mutex);
            if (g_pending_pick)
            {
                g_last_error = "A contact picker is already open";
                call_once(callback, result_error(kBusy, g_last_error));
                return kBusy;
            }
            g_pending_pick = callback;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            GMContactsPickerDelegate* del = multiple ? [[GMContactsMultiPickerDelegate alloc] init]
                                                     : [[GMContactsSinglePickerDelegate alloc] init];
            del.fields = fields;
            {
                std::lock_guard<std::mutex> lock(g_mutex);
                g_picker_delegate = del;
            }
            CNContactPickerViewController* picker = [[CNContactPickerViewController alloc] init];
            picker.delegate = del;
            UIViewController* top = g_controller;
            while (top.presentedViewController) top = top.presentedViewController;
            [top presentViewController:picker animated:YES completion:nil];
        });
        return kOk;
#else
        (void)multiple;
        std::int32_t e = fail(kUnsupported, "The contact picker is not available on macOS: use contacts_query");
        call_once(callback, result_error(e, last_error_copy()));
        return e;
#endif
    }

    std::int32_t query(const std::optional<ContactsQuery>& options, const GMFunction& callback)
    {
        std::string search;
        std::int32_t fields = F_DEFAULT, offset = 0, limit = 50;
        if (options)
        {
            search = options->search.value_or("");
            fields = options->fields.value_or(F_DEFAULT);
            offset = options->offset.value_or(0);
            limit = options->limit.value_or(50);
        }
        if (offset < 0 || limit < 1 || limit > kMaxLimit || (fields & ~F_ALL) != 0)
        {
            std::int32_t e = fail(kInvalidArgument, "contacts_query: offset must be >= 0, limit 1..500, fields ContactsField flags");
            call_once(callback, result_error(e, last_error_copy()));
            return e;
        }
        if (!can_read(current_permission()))
        {
            std::int32_t e = fail(kPermissionDenied, "No contacts permission: call contacts_request_permission first");
            call_once(callback, result_error(e, last_error_copy()));
            return e;
        }
        GMFunction cb = callback;
        NSString* term = [NS(search) stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        dispatch_async(io_queue(), ^{
            @autoreleasepool {
                CNContactStore* store = [[CNContactStore alloc] init];
                NSError* err = nil;
                NSMutableArray<NSString*>* ordered = [NSMutableArray array];
                if (term.length == 0)
                {
                    CNContactFetchRequest* req = [[CNContactFetchRequest alloc] initWithKeysToFetch:sort_keys()];
                    req.sortOrder = CNContactSortOrderUserDefault;
                    BOOL ok = [store enumerateContactsWithFetchRequest:req error:&err usingBlock:^(CNContact* c, BOOL*) {
                        [ordered addObject:c.identifier];
                    }];
                    if (!ok)
                    {
                        std::int32_t e = fail(kFailed, "contacts_query failed: " + S(err.localizedDescription));
                        call_once(cb, result_error(e, last_error_copy()));
                        return;
                    }
                }
                else
                {
                    NSMutableDictionary<NSString*, CNContact*>* found = [NSMutableDictionary dictionary];
                    NSMutableArray<NSPredicate*>* preds = [NSMutableArray arrayWithObject:[CNContact predicateForContactsMatchingName:term]];
                    if ([term rangeOfCharacterFromSet:[NSCharacterSet decimalDigitCharacterSet]].location != NSNotFound)
                    {
                        CNPhoneNumber* pn = [CNPhoneNumber phoneNumberWithStringValue:term];
                        if (pn) [preds addObject:[CNContact predicateForContactsMatchingPhoneNumber:pn]];
                    }
                    if ([term containsString:@"@"]) [preds addObject:[CNContact predicateForContactsMatchingEmailAddress:term]];
                    for (NSPredicate* p in preds)
                    {
                        NSError* e2 = nil;
                        NSArray<CNContact*>* list = [store unifiedContactsMatchingPredicate:p keysToFetch:sort_keys() error:&e2];
                        for (CNContact* c in list) found[c.identifier] = c;
                    }
                    NSArray<CNContact*>* all = [found.allValues sortedArrayUsingComparator:[CNContact comparatorForNameSortOrder:CNContactSortOrderUserDefault]];
                    for (CNContact* c in all) [ordered addObject:c.identifier];
                }
                ContactsResult r{};
                r.success = true; r.error = kOk; r.cancelled = false;
                r.total = (std::int32_t)ordered.count;
                r.offset = offset;
                if (offset < r.total)
                {
                    NSArray<NSString*>* ids = [ordered subarrayWithRange:NSMakeRange(offset, std::min<NSUInteger>(limit, ordered.count - offset))];
                    NSError* e3 = nil;
                    NSArray<CNContact*>* page = [store unifiedContactsMatchingPredicate:[CNContact predicateForContactsWithIdentifiers:ids]
                                                                            keysToFetch:keys_for(fields) error:&e3];
                    NSMutableDictionary<NSString*, CNContact*>* byId = [NSMutableDictionary dictionary];
                    for (CNContact* c in page) byId[c.identifier] = c;
                    for (NSString* i in ids)
                    {
                        CNContact* c = byId[i];
                        if (c) r.contacts.push_back(to_contact(c, fields));
                    }
                }
                r.has_more = offset + (std::int32_t)r.contacts.size() < r.total;
                NSLog(@"GMContacts: contacts_query: %d of %d", (int)r.contacts.size(), (int)r.total);
                call_once(cb, r);
            }
        });
        return kOk;
    }

    std::int32_t get(std::string_view id, std::int32_t fields, const GMFunction& callback)
    {
        if (id.empty() || (fields & ~F_ALL) != 0)
        {
            std::int32_t e = fail(kInvalidArgument, "contacts_get: id must be a contact id, fields ContactsField flags");
            call_once(callback, result_error(e, last_error_copy()));
            return e;
        }
        if (!can_read(current_permission()))
        {
            std::int32_t e = fail(kPermissionDenied, "No contacts permission: call contacts_request_permission first");
            call_once(callback, result_error(e, last_error_copy()));
            return e;
        }
        GMFunction cb = callback;
        NSString* ident = NS(id);
        dispatch_async(io_queue(), ^{
            @autoreleasepool {
                CNContactStore* store = [[CNContactStore alloc] init];
                NSError* err = nil;
                CNContact* c = [store unifiedContactWithIdentifier:ident keysToFetch:keys_for(fields) error:&err];
                if (c == nil)
                {
                    std::int32_t e = fail(kNotFound, "No contact with that id");
                    call_once(cb, result_error(e, last_error_copy()));
                    return;
                }
                ContactsResult r{};
                r.success = true; r.error = kOk; r.total = 1;
                r.contacts.push_back(to_contact(c, fields));
                call_once(cb, r);
            }
        });
        return kOk;
    }

    std::int32_t get_thumbnail(std::string_view id, bool full_size, const GMFunction& callback)
    {
        if (id.empty())
        {
            std::int32_t e = fail(kInvalidArgument, "contacts_get_thumbnail: id must be a contact id");
            call_once(callback, image_error(e, last_error_copy()));
            return e;
        }
        if (!can_read(current_permission()))
        {
            std::int32_t e = fail(kPermissionDenied, "No contacts permission: call contacts_request_permission first");
            call_once(callback, image_error(e, last_error_copy()));
            return e;
        }
        GMFunction cb = callback;
        NSString* ident = NS(id);
        dispatch_async(io_queue(), ^{
            @autoreleasepool {
                CNContactStore* store = [[CNContactStore alloc] init];
                NSError* err = nil;
                NSString* key = full_size ? CNContactImageDataKey : CNContactThumbnailImageDataKey;
                CNContact* c = [store unifiedContactWithIdentifier:ident keysToFetch:@[ key ] error:&err];
                if (c == nil)
                {
                    std::int32_t e = fail(kNotFound, "No contact with that id");
                    call_once(cb, image_error(e, last_error_copy()));
                    return;
                }
                NSData* data = full_size ? c.imageData : c.thumbnailImageData;
                ContactsImageResult r{};
                r.success = true; r.error = kOk;
                if (data != nil)
                {
                    auto img = decode(data, full_size ? kMaxFullPhotoSide : 0);
                    if (img)
                    {
                        r.image = store_image(img);
                        if (r.image == 0)
                        {
                            call_once(cb, image_error(kFailed, last_error_copy()));
                            return;
                        }
                        r.width = img->width;
                        r.height = img->height;
                    }
                }
                call_once(cb, r);
            }
        });
        return kOk;
    }

    std::int32_t watch(const GMFunction& callback)
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        g_watch = callback;
        g_last_seen_permission = current_permission();
        if (!g_store_observer)
        {
            g_store_observer = [[NSNotificationCenter defaultCenter] addObserverForName:CNContactStoreDidChangeNotification
                object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification*) { on_store_changed(); }];
        }
        if (!g_active_observer)
        {
#if TARGET_OS_IOS
            NSNotificationName name = UIApplicationDidBecomeActiveNotification;
#else
            NSNotificationName name = NSApplicationDidBecomeActiveNotification;
#endif
            g_active_observer = [[NSNotificationCenter defaultCenter] addObserverForName:name object:nil
                queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification*) { on_app_active(); }];
        }
        return kOk;
    }

    std::int32_t unwatch()
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        g_watch = nullptr;
        remove_observers_locked();
        return kOk;
    }

    std::int32_t image_width(std::int32_t image)
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        auto it = g_images.find(image);
        if (it == g_images.end()) { g_last_error = "Unknown image handle"; return kInvalidHandle; }
        return it->second->width;
    }

    std::int32_t image_height(std::int32_t image)
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        auto it = g_images.find(image);
        if (it == g_images.end()) { g_last_error = "Unknown image handle"; return kInvalidHandle; }
        return it->second->height;
    }

    std::int32_t image_read(std::int32_t image, gm::wire::GMBuffer buffer, std::int32_t offset)
    {
        std::shared_ptr<Image> img;
        {
            std::lock_guard<std::mutex> lock(g_mutex);
            auto it = g_images.find(image);
            if (it == g_images.end()) { g_last_error = "Unknown image handle"; return kInvalidHandle; }
            img = it->second;
        }
        size_t need = img->rgba.size();
        if (buffer.data() == nullptr || offset < 0 || (std::uint64_t)offset + need > buffer.length())
            return fail(kInvalidArgument, "contacts_image_read: the buffer needs " + std::to_string(need) + " bytes from offset " + std::to_string(offset));
        std::memcpy(static_cast<std::uint8_t*>(buffer.data()) + offset, img->rgba.data(), need);
        return (std::int32_t)need;
    }

    std::int32_t image_free(std::int32_t image)
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        if (g_images.erase(image) == 0) { g_last_error = "Unknown image handle"; return kInvalidHandle; }
        return kOk;
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Writing
    // ---------------------------------------------------------------------------------------------------------------

    static std::int32_t write_check()
    {
        if (!write_is_enabled())
            return fail(kWriteDisabled, "Writing is off: turn on the GMContacts option \"Enable writing\" (Info.plist GMContactsWriteEnabled)");
        if (current_permission() != kPermFull && current_permission() != kPermLimited)
            return fail(kPermissionDenied, "No contacts permission: call contacts_request_permission(ContactsAccess.ReadWrite)");
        return kOk;
    }

    static NSArray* write_keys(const ContactsInput& in)
    {
        NSMutableArray* keys = [NSMutableArray arrayWithObject:CNContactIdentifierKey];
        if (in.given_name) [keys addObject:CNContactGivenNameKey];
        if (in.middle_name) [keys addObject:CNContactMiddleNameKey];
        if (in.family_name) [keys addObject:CNContactFamilyNameKey];
        if (in.name_prefix) [keys addObject:CNContactNamePrefixKey];
        if (in.name_suffix) [keys addObject:CNContactNameSuffixKey];
        if (in.nickname) [keys addObject:CNContactNicknameKey];
        if (in.organization) [keys addObject:CNContactOrganizationNameKey];
        if (in.job_title) [keys addObject:CNContactJobTitleKey];
        if (in.phones) [keys addObject:CNContactPhoneNumbersKey];
        if (in.emails) [keys addObject:CNContactEmailAddressesKey];
        if (in.addresses) [keys addObject:CNContactPostalAddressesKey];
        if (in.urls) [keys addObject:CNContactUrlAddressesKey];
        if (in.birthday) [keys addObject:CNContactBirthdayKey];
        if (in.note && notes_enabled()) [keys addObject:CNContactNoteKey];
        return keys;
    }

    static void apply_input(CNMutableContact* m, const ContactsInput& in)
    {
        if (in.given_name) m.givenName = NS(*in.given_name);
        if (in.middle_name) m.middleName = NS(*in.middle_name);
        if (in.family_name) m.familyName = NS(*in.family_name);
        if (in.name_prefix) m.namePrefix = NS(*in.name_prefix);
        if (in.name_suffix) m.nameSuffix = NS(*in.name_suffix);
        if (in.nickname) m.nickname = NS(*in.nickname);
        if (in.organization) m.organizationName = NS(*in.organization);
        if (in.job_title) m.jobTitle = NS(*in.job_title);
        if (in.phones)
        {
            NSMutableArray* list = [NSMutableArray array];
            for (const auto& p : *in.phones)
                if (!p.number.empty())
                    [list addObject:[CNLabeledValue labeledValueWithLabel:label_in(p.label, true)
                                                                    value:[CNPhoneNumber phoneNumberWithStringValue:NS(p.number)]]];
            m.phoneNumbers = list;
        }
        if (in.emails)
        {
            NSMutableArray* list = [NSMutableArray array];
            for (const auto& e : *in.emails)
                if (!e.address.empty())
                    [list addObject:[CNLabeledValue labeledValueWithLabel:label_in(e.label, false) value:NS(e.address)]];
            m.emailAddresses = list;
        }
        if (in.addresses)
        {
            NSMutableArray* list = [NSMutableArray array];
            for (const auto& a : *in.addresses)
            {
                CNMutablePostalAddress* pa = [[CNMutablePostalAddress alloc] init];
                pa.street = NS(a.street.empty() ? a.formatted : a.street);
                pa.city = NS(a.city);
                pa.state = NS(a.region);
                pa.postalCode = NS(a.postcode);
                pa.country = NS(a.country);
                [list addObject:[CNLabeledValue labeledValueWithLabel:label_in(a.label, false) value:pa]];
            }
            m.postalAddresses = list;
        }
        if (in.urls)
        {
            NSMutableArray* list = [NSMutableArray array];
            for (const auto& u : *in.urls)
                if (!u.empty()) [list addObject:[CNLabeledValue labeledValueWithLabel:CNLabelOther value:NS(u)]];
            m.urlAddresses = list;
        }
        if (in.birthday) m.birthday = in.birthday->empty() ? nil : birthday_in(*in.birthday);
        if (in.note && notes_enabled()) m.note = NS(*in.note);
    }

    std::int32_t add(const ContactsInput& contact, const GMFunction& callback)
    {
        std::int32_t e = write_check();
        if (e == kOk && !birthday_ok(contact.birthday))
            e = fail(kInvalidArgument, "contacts_add: birthday must be \"YYYY-MM-DD\" or \"--MM-DD\"");
        if (e != kOk)
        {
            call_once(callback, write_result(e, last_error_copy(), ""));
            return e;
        }
        GMFunction cb = callback;
        ContactsInput in = contact;
        dispatch_async(io_queue(), ^{
            @autoreleasepool {
                CNMutableContact* m = [[CNMutableContact alloc] init];
                apply_input(m, in);
                CNSaveRequest* req = [[CNSaveRequest alloc] init];
                [req addContact:m toContainerWithIdentifier:nil];
                NSError* err = nil;
                CNContactStore* store = [[CNContactStore alloc] init];
                if (![store executeSaveRequest:req error:&err])
                {
                    std::int32_t e2 = fail(err.code == CNErrorCodeAuthorizationDenied ? kPermissionDenied : kFailed,
                                           "contacts_add failed: " + S(err.localizedDescription));
                    call_once(cb, write_result(e2, last_error_copy(), ""));
                    return;
                }
                call_once(cb, write_result(kOk, "", S(m.identifier)));
            }
        });
        return kOk;
    }

    std::int32_t update(std::string_view id, const ContactsInput& contact, const GMFunction& callback)
    {
        std::int32_t e = write_check();
        if (e == kOk && id.empty()) e = fail(kInvalidArgument, "contacts_update: id must be a contact id");
        if (e == kOk && !birthday_ok(contact.birthday))
            e = fail(kInvalidArgument, "contacts_update: birthday must be \"YYYY-MM-DD\" or \"--MM-DD\"");
        if (e != kOk)
        {
            call_once(callback, write_result(e, last_error_copy(), std::string(id)));
            return e;
        }
        GMFunction cb = callback;
        ContactsInput in = contact;
        NSString* ident = NS(id);
        std::string sid(id);
        dispatch_async(io_queue(), ^{
            @autoreleasepool {
                CNContactStore* store = [[CNContactStore alloc] init];
                NSError* err = nil;
                CNContact* c = [store unifiedContactWithIdentifier:ident keysToFetch:write_keys(in) error:&err];
                if (c == nil)
                {
                    std::int32_t e2 = fail(kNotFound, "No contact with that id");
                    call_once(cb, write_result(e2, last_error_copy(), sid));
                    return;
                }
                CNMutableContact* m = [c mutableCopy];
                apply_input(m, in);
                CNSaveRequest* req = [[CNSaveRequest alloc] init];
                [req updateContact:m];
                if (![store executeSaveRequest:req error:&err])
                {
                    std::int32_t e2 = fail(err.code == CNErrorCodeAuthorizationDenied ? kPermissionDenied : kFailed,
                                           "contacts_update failed: " + S(err.localizedDescription));
                    call_once(cb, write_result(e2, last_error_copy(), sid));
                    return;
                }
                call_once(cb, write_result(kOk, "", sid));
            }
        });
        return kOk;
    }

    std::int32_t remove(std::string_view id, const GMFunction& callback)
    {
        std::int32_t e = write_check();
        if (e == kOk && id.empty()) e = fail(kInvalidArgument, "contacts_delete: id must be a contact id");
        if (e != kOk)
        {
            call_once(callback, write_result(e, last_error_copy(), std::string(id)));
            return e;
        }
        GMFunction cb = callback;
        NSString* ident = NS(id);
        std::string sid(id);
        dispatch_async(io_queue(), ^{
            @autoreleasepool {
                CNContactStore* store = [[CNContactStore alloc] init];
                NSError* err = nil;
                CNContact* c = [store unifiedContactWithIdentifier:ident keysToFetch:@[ CNContactIdentifierKey ] error:&err];
                if (c == nil)
                {
                    std::int32_t e2 = fail(kNotFound, "No contact with that id");
                    call_once(cb, write_result(e2, last_error_copy(), sid));
                    return;
                }
                CNSaveRequest* req = [[CNSaveRequest alloc] init];
                [req deleteContact:[c mutableCopy]];
                if (![store executeSaveRequest:req error:&err])
                {
                    std::int32_t e2 = fail(err.code == CNErrorCodeAuthorizationDenied ? kPermissionDenied : kFailed,
                                           "contacts_delete failed: " + S(err.localizedDescription));
                    call_once(cb, write_result(e2, last_error_copy(), sid));
                    return;
                }
                call_once(cb, write_result(kOk, "", sid));
            }
        });
        return kOk;
    }
}
