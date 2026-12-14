// ##### extgen :: Auto-generated file do not edit!! #####

#import <objc/runtime.h>
#import "core/GMExtUtils.h"
#import "GMContactsInternal_ios.h"


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

extern "C" const char* extGetVersion(char* _ext);

// Adapter: matches const signature expected by the C++ API
static const char* ExtGetVersion(const char* ext)
{
    return extGetVersion(const_cast<char*>(ext));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@interface GMContactsInternal ()
{
    gm::runtime::DispatchQueue __dispatch_queue;
    std::queue<gm::wire::GMBuffer> __buffer_queue;
    id<GMContactsInterface> __impl;
}@end


@implementation GMContactsInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMContactsInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    ri.ExtGetVersion = &ExtGetVersion;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (instancetype)init
{
    self = [super init];
    if (self)
    {
        __impl = (id<GMContactsInterface>)self;
    }
    return self;
}
- (char*)__EXT_NATIVE__contacts_get_version
{
    static std::string __result;
    __result = [__impl contacts_get_version];

    return (char*)__result.c_str();
}

- (char*)__EXT_NATIVE__contacts_last_error
{
    static std::string __result;
    __result = [__impl contacts_last_error];

    return (char*)__result.c_str();
}

- (double)__EXT_NATIVE__contacts_shutdown
{
    [__impl contacts_shutdown];

    return 0;
}

- (double)__EXT_NATIVE__contacts_is_supported
{
    bool __result = [__impl contacts_is_supported];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_picker_is_supported
{
    bool __result = [__impl contacts_picker_is_supported];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_write_is_enabled
{
    bool __result = [__impl contacts_write_is_enabled];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_get_permission:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: access, type: enum ContactsAccess
    gm_enums::ContactsAccess access = gm::wire::codec::readValue<gm_enums::ContactsAccess>(__br);

    std::int32_t __result = [__impl contacts_get_permission:access];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_request_permission:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: access, type: enum ContactsAccess
    gm_enums::ContactsAccess access = gm::wire::codec::readValue<gm_enums::ContactsAccess>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl contacts_request_permission:access callback:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_manage_limited_access:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl contacts_manage_limited_access:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_open_settings
{
    std::int32_t __result = [__impl contacts_open_settings];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_pick:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: fields, type: Int32
    std::int32_t fields = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: multiple, type: Bool
    bool multiple = gm::wire::codec::readValue<bool>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl contacts_pick:fields multiple:multiple callback:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_query:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: options, type: optional<struct ContactsQuery>
    std::optional<gm_structs::ContactsQuery> options = gm::wire::codec::readOptional<gm_structs::ContactsQuery>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl contacts_query:options callback:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_get:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: id, type: String
    std::string_view id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: fields, type: Int32
    std::int32_t fields = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl contacts_get:id fields:fields callback:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_get_thumbnail:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: id, type: String
    std::string_view id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: full_size, type: Bool
    bool full_size = gm::wire::codec::readValue<bool>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl contacts_get_thumbnail:id full_size:full_size callback:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_watch:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl contacts_watch:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_unwatch
{
    std::int32_t __result = [__impl contacts_unwatch];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_image_width:(double)image
{
    std::int32_t __result = [__impl contacts_image_width:image];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_image_height:(double)image
{
    std::int32_t __result = [__impl contacts_image_height:image];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_image_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: image, type: Int32
    std::int32_t image = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    std::int32_t __result = [__impl contacts_image_read:image buffer:buffer offset:offset];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_image_free:(double)image
{
    std::int32_t __result = [__impl contacts_image_free:image];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: contact, type: struct ContactsInput
    gm_structs::ContactsInput contact = gm::wire::codec::readValue<gm_structs::ContactsInput>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl contacts_add:contact callback:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_update:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: id, type: String
    std::string_view id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: contact, type: struct ContactsInput
    gm_structs::ContactsInput contact = gm::wire::codec::readValue<gm_structs::ContactsInput>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl contacts_update:id contact:contact callback:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__contacts_delete:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: id, type: String
    std::string_view id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl contacts_delete:id callback:callback];

    return static_cast<double>(__result);
}

// Internal function used for fetching dispatched function calls to GML
- (double)__EXT_NATIVE__GMContacts_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

// Internal function used for queueing buffers to native code
- (double)__EXT_NATIVE__GMContacts_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::wire::GMBuffer __buff{ __arg_buffer, static_cast<uint64_t>(__arg_buffer_length) };
    __buffer_queue.push(__buff);
    return 1.0;
}

@end

