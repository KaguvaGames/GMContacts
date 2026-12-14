// GMContacts: the Contacts framework code shared by iOS (objc mode: GMContacts_ios.mm forwards here) and macOS
// (native mode: GMContacts_macos.mm forwards here). The structs come from the generated header of the platform
// being built; both define the same gm_structs / gm_enums.
#pragma once

#include <TargetConditionals.h>
#if TARGET_OS_IOS || TARGET_OS_TV
#include "ios/GMContactsInternal_ios.h"
#else
#include "native/GMContactsInternal_native.h"
#endif

#include <cstdint>
#include <optional>
#include <string>
#include <string_view>

namespace gmcontacts
{
    std::string version();
    std::string last_error();
    void shutdown();
    bool is_supported();
    bool picker_is_supported();
    bool write_is_enabled();
    std::int32_t get_permission(gm_enums::ContactsAccess access);
    std::int32_t request_permission(gm_enums::ContactsAccess access, const gm::wire::GMFunction& callback);
    std::int32_t manage_limited_access(const gm::wire::GMFunction& callback);
    std::int32_t open_settings();
    std::int32_t pick(std::int32_t fields, bool multiple, const gm::wire::GMFunction& callback);
    std::int32_t query(const std::optional<gm_structs::ContactsQuery>& options, const gm::wire::GMFunction& callback);
    std::int32_t get(std::string_view id, std::int32_t fields, const gm::wire::GMFunction& callback);
    std::int32_t get_thumbnail(std::string_view id, bool full_size, const gm::wire::GMFunction& callback);
    std::int32_t watch(const gm::wire::GMFunction& callback);
    std::int32_t unwatch();
    std::int32_t image_width(std::int32_t image);
    std::int32_t image_height(std::int32_t image);
    std::int32_t image_read(std::int32_t image, gm::wire::GMBuffer buffer, std::int32_t offset);
    std::int32_t image_free(std::int32_t image);
    std::int32_t add(const gm_structs::ContactsInput& contact, const gm::wire::GMFunction& callback);
    std::int32_t update(std::string_view id, const gm_structs::ContactsInput& contact, const gm::wire::GMFunction& callback);
    std::int32_t remove(std::string_view id, const gm::wire::GMFunction& callback);
}
