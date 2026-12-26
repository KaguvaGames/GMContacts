# GMContacts

Device contacts for GameMaker: permission, the system contact picker, query and search with paging, contact fields and
thumbnails, change notifications, and optional add / edit / delete. All functions start with `contacts_`.

| Platform | Support |
|---|---|
| Android | Full (ContactsContract). The picker needs no permission. |
| iOS 15+ | Full (Contacts framework), including iOS 18 limited access (`ContactsPermission.Limited`). |
| macOS | Permission, query, get, thumbnails, watch and writes (Contacts framework). There is no system picker on macOS (`contacts_pick` reports `Unsupported`). |
| HTML5 | Picker only, through the Contact Picker API (Chrome on Android). Every other browser reports `Unsupported`. |
| Windows, Linux | `Unsupported` (no system address book). Every call returns `ContactsError.Unsupported` and calls its callback once. |

Built with extgen. Edit only `extensions/GMContacts/source/spec.gmidl` and `source/src/`, then regenerate (see
`source/GMContacts_gml/extensions/GMContacts/source/config.json`) and run
`perl D:\Github\GMRtMidi\tools\patch_extcore_web.pl source/GMContacts_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml`
(extgen's callback handles are all 0 in a browser). The script `GMContacts_web` holds the other two web fixes and is
part of the extension: copy it into a game together with `GMContacts_API` and `ExtensionCore_api`.

## When to use it

**A good choice for:**

- Letting a player choose a friend to invite with the phone's own contact picker, which needs no permission on Android and iOS.
- Friend lists that need search, pages, photos and a notice when the address book changes, on Android, iOS and macOS.

**Better with something else:**

- Inviting friends with a link, a room code or a QR code (GMQRCode): no contacts, no permission and fewer store rules.
- Windows and Linux games, and most browsers: there is no address book there. On the web only the picker in Chrome on Android works.
- A release with no time to test on phones: the automatic test refuses to run on real ones, to protect the owner's contacts.

## How results come back

Every operation that takes time takes a callback. The call returns a `ContactsError` at once (`Ok` means the work
started). The callback is then called exactly once, on the game thread, with a result struct, even when the call
returned an error. There is nothing to poll.

```gml
contacts_request_permission(ContactsAccess.Read, function(_r) {
    if (_r.permission == ContactsPermission.Full || _r.permission == ContactsPermission.Limited)
    {
        var _opt = new ContactsQuery();   // a ContactsQuery instance, not a plain struct
        _opt.search = "ann"; _opt.fields = ContactsField.Default; _opt.offset = 0; _opt.limit = 50;
        contacts_query(_opt, function(_q) {
            if (!_q.success) { show_debug_message(_q.message); return; }
            for (var _i = 0; _i < array_length(_q.contacts); _i++)
                show_debug_message(_q.contacts[_i].display_name);
            // _q.total, _q.has_more: ask for the next page with offset += limit
        });
    }
});
```

## API

| Function | What it does |
|---|---|
| `contacts_get_version()` | Version string. |
| `contacts_last_error()` | Text of the last error. |
| `contacts_is_supported()` | Whether this platform has an address book. |
| `contacts_picker_is_supported()` | Whether `contacts_pick` can open a system picker here. |
| `contacts_write_is_enabled()` | Whether the "Enable writing" option was on for this build. |
| `contacts_get_permission(access)` | `ContactsPermission` now, without asking. |
| `contacts_request_permission(access, cb)` | Asks the user (once; later calls report the stored answer). `cb(ContactsPermissionResult)`. |
| `contacts_manage_limited_access(cb)` | iOS 18 limited access management. Currently reports `Unsupported` (Apple only offers it from SwiftUI); send the user to `contacts_open_settings()` instead. |
| `contacts_open_settings()` | Opens this app's page in the system settings. |
| `contacts_pick(fields, multiple, cb)` | System picker. Needs no permission on Android and iOS. `cb(ContactsResult)`, `cancelled` true when the user backed out. |
| `contacts_query(options, cb)` | Page of contacts. `options` is a `new ContactsQuery()` with optional `search, fields, offset, limit` (a plain struct is rejected). Search matches names, phone numbers and e-mail addresses. On Android a phone number matches however it is written (with or without the country code, spaces or punctuation), and 4 or more digits match any part of it; iOS and macOS use Apple's own number matching. Sorted by the system's name order. |
| `contacts_get(id, fields, cb)` | One contact by id. |
| `contacts_get_thumbnail(id, full_size, cb)` | Photo decoded to RGBA. `cb(ContactsImageResult)` with an `image` handle, `width`, `height`. |
| `contacts_image_width/height(image)`, `contacts_image_read(image, buffer, offset)`, `contacts_image_free(image)` | Copy the RGBA pixels into your buffer (`width*height*4` bytes) and free the handle. |
| `contacts_watch(cb)`, `contacts_unwatch()` | `cb(ContactsChangeEvent)` when the address book changes (`StoreChanged`) or the permission changes (`PermissionChanged`). Debounced. |
| `contacts_add(contact, cb)`, `contacts_update(id, contact, cb)`, `contacts_delete(id, cb)` | Writes, only when "Enable writing" is on (else `WriteDisabled`). `contact` is a `new ContactsInput()` (not a plain struct): every field optional; on update, a field you set replaces that field, the rest stay. `cb(ContactsWriteResult)` with the new `id`. |
| `contacts_shutdown()` | Called by the runner at game end. |

`fields` is a mask of `ContactsField` flags: `Names, Phones, Emails, Addresses, Organization, Birthday, Note, Urls,
Thumbnail`, plus `Default` (names, phones, e-mails) and `All`. Ask only for what you show: every field costs time.

Contact ids are opaque strings. On Android they survive contact merges (lookup key); on Apple they are
`CNContact.identifier`. Keep them only while the game runs, or be ready for `NotFound`.

Birthdays are `"YYYY-MM-DD"`, or `"--MM-DD"` when the year is unknown.

Errors (`ContactsError`): `Ok, Unsupported, PermissionDenied, Busy, NotFound, InvalidArgument, Cancelled, NoActivity,
Failed, WriteDisabled, InvalidHandle, MissingUsageDescription`.

## Extension options

| Option | Default | Effect |
|---|---|---|
| Android: request READ_CONTACTS | on | Adds `READ_CONTACTS` to the manifest. Turn it off when you only use the picker: then the app asks for no contacts permission at all. |
| Enable writing | off | Allows `contacts_add / update / delete`. Android: adds `WRITE_CONTACTS`. iOS: adds `GMContactsWriteEnabled` to Info.plist. |
| iOS: contacts usage description | "This game shows your contacts so you can find and invite friends." | `NSContactsUsageDescription`. Write your own sentence: App Review rejects vague ones. |
| iOS: notes entitlement | off | Reads and writes the `note` field. Needs Apple's approval of the `com.apple.developer.contacts.notes` entitlement; without it, a fetch that asks for notes fails. |

### What the extension injects

Android manifest (inside `<manifest>`):

```xml
<!-- "Android: request READ_CONTACTS" on -->
<uses-permission android:name="android.permission.READ_CONTACTS" />
<!-- "Enable writing" on -->
<uses-permission android:name="android.permission.WRITE_CONTACTS" />
<!-- always: lets the app find the contact picker on Android 11+ -->
<queries>
    <intent>
        <action android:name="android.intent.action.PICK" />
        <data android:mimeType="vnd.android.cursor.dir/contact" />
    </intent>
</queries>
```

iOS Info.plist:

```xml
<key>NSContactsUsageDescription</key>
<string>(the "iOS: contacts usage description" option)</string>
<!-- "Enable writing" on -->
<key>GMContactsWriteEnabled</key><true/>
<!-- "iOS: notes entitlement" on -->
<key>GMContactsNotesEnabled</key><true/>
```

iOS entitlements ("iOS: notes entitlement" on only):

```xml
<key>com.apple.developer.contacts.notes</key><true/>
```

### macOS

GameMaker's macOS export has no Info.plist injection, so add these to the exported app yourself (Xcode target, or
the `.app`'s `Contents/Info.plist` before signing):

```xml
<key>NSContactsUsageDescription</key>
<string>Why your game needs contacts.</string>
<key>GMContactsWriteEnabled</key><true/>   <!-- only if you write -->
```

A sandboxed app (Mac App Store) also needs the entitlement:

```xml
<key>com.apple.security.personal-information.addressbook</key><true/>
```

Without `NSContactsUsageDescription`, `contacts_request_permission` returns `MissingUsageDescription` instead of
letting macOS kill the app.

## Store rules

- **Google Play:** READ_CONTACTS and WRITE_CONTACTS are personal data. Your Play listing needs a privacy policy, the
  Data safety form must declare contacts, and the app must show a prominent in-app disclosure before asking if contacts
  leave the device. If you only need a few contacts the user chooses, use `contacts_pick` with "request READ_CONTACTS"
  off: no permission, no dialog.
- **Apple:** the usage description must say what the game does with contacts. Uploading contacts needs the user's
  consent and a privacy policy. The notes entitlement needs Apple's approval.
- **Any store:** never upload a whole address book without explicit consent. The demo in this repo only shows data
  on screen; it never sends or logs it.

## Demo

`source/GMContacts_gml` (portrait 720x1280) has four tabs: **Permission** (status and request), **Picker**, **List**
(search, paging, thumbnails) and **Tests** (the autotest's output). See [TESTING.md](TESTING.md) for the autotest.

## Support

GMContacts is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMContacts: free to use, also in games you sell. Your game's credits must say "Uses GMContacts by Kaguva Games". See [LICENSE](LICENSE).
