// iOS (extgen objc mode): forwards every call to the shared Apple core (src/apple/GMContactsCore.mm).
#import "GMContacts_ios.h"
#import "../apple/GMContactsCore.h"

@implementation GMContacts

- (std::string)contacts_get_version { return gmcontacts::version(); }
- (std::string)contacts_last_error { return gmcontacts::last_error(); }
- (void)contacts_shutdown { gmcontacts::shutdown(); }
- (bool)contacts_is_supported { return gmcontacts::is_supported(); }
- (bool)contacts_picker_is_supported { return gmcontacts::picker_is_supported(); }
- (bool)contacts_write_is_enabled { return gmcontacts::write_is_enabled(); }
- (std::int32_t)contacts_get_permission:(gm_enums::ContactsAccess)access { return gmcontacts::get_permission(access); }
- (std::int32_t)contacts_request_permission:(gm_enums::ContactsAccess)access callback:(gm::wire::GMFunction)callback
{
    return gmcontacts::request_permission(access, callback);
}
- (std::int32_t)contacts_manage_limited_access:(gm::wire::GMFunction)callback { return gmcontacts::manage_limited_access(callback); }
- (std::int32_t)contacts_open_settings { return gmcontacts::open_settings(); }
- (std::int32_t)contacts_pick:(std::int32_t)fields multiple:(bool)multiple callback:(gm::wire::GMFunction)callback
{
    return gmcontacts::pick(fields, multiple, callback);
}
- (std::int32_t)contacts_query:(std::optional<gm_structs::ContactsQuery>)options callback:(gm::wire::GMFunction)callback
{
    return gmcontacts::query(options, callback);
}
- (std::int32_t)contacts_get:(std::string_view)id fields:(std::int32_t)fields callback:(gm::wire::GMFunction)callback
{
    return gmcontacts::get(id, fields, callback);
}
- (std::int32_t)contacts_get_thumbnail:(std::string_view)id full_size:(bool)full_size callback:(gm::wire::GMFunction)callback
{
    return gmcontacts::get_thumbnail(id, full_size, callback);
}
- (std::int32_t)contacts_watch:(gm::wire::GMFunction)callback { return gmcontacts::watch(callback); }
- (std::int32_t)contacts_unwatch { return gmcontacts::unwatch(); }
- (std::int32_t)contacts_image_width:(std::int32_t)image { return gmcontacts::image_width(image); }
- (std::int32_t)contacts_image_height:(std::int32_t)image { return gmcontacts::image_height(image); }
- (std::int32_t)contacts_image_read:(std::int32_t)image buffer:(gm::wire::GMBuffer)buffer offset:(std::int32_t)offset
{
    return gmcontacts::image_read(image, buffer, offset);
}
- (std::int32_t)contacts_image_free:(std::int32_t)image { return gmcontacts::image_free(image); }
- (std::int32_t)contacts_add:(const gm_structs::ContactsInput&)contact callback:(gm::wire::GMFunction)callback
{
    return gmcontacts::add(contact, callback);
}
- (std::int32_t)contacts_update:(std::string_view)id contact:(const gm_structs::ContactsInput&)contact callback:(gm::wire::GMFunction)callback
{
    return gmcontacts::update(id, contact, callback);
}
- (std::int32_t)contacts_delete:(std::string_view)id callback:(gm::wire::GMFunction)callback
{
    return gmcontacts::remove(id, callback);
}

@end
