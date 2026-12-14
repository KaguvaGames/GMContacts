// Windows and Linux: there is no device address book. Every call reports ContactsError.Unsupported, and every
// async call still calls its callback once (success = false), so games can share one code path on every platform.
// macOS uses GMContacts_macos.mm instead (src/CMakeLists.txt picks the files).
#include "GMContacts_native.h"

#if !defined(__APPLE__)

#include <mutex>

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

namespace
{
    constexpr std::int32_t kUnsupported = -1;
    constexpr std::int32_t kInvalidHandle = -10;
    constexpr std::int32_t kPermUnsupported = -1;
    const char* kMessage = "Device contacts are not available on this platform";

    std::int32_t unsupported_result(const GMFunction& cb, int kind)
    {
        if (!cb) return kUnsupported;
        switch (kind)
        {
            case 0: { ContactsPermissionResult r{}; r.success = false; r.error = kUnsupported; r.message = kMessage; r.permission = kPermUnsupported; cb.call(r); break; }
            case 1: { ContactsResult r{}; r.success = false; r.error = kUnsupported; r.message = kMessage; cb.call(r); break; }
            case 2: { ContactsImageResult r{}; r.success = false; r.error = kUnsupported; r.message = kMessage; cb.call(r); break; }
            default: { ContactsWriteResult r{}; r.success = false; r.error = kUnsupported; r.message = kMessage; cb.call(r); break; }
        }
        return kUnsupported;
    }
}

#if defined(_WIN32)
std::string contacts_get_version() { return "GMContacts 1.0.0 (windows: unsupported)"; }
#else
std::string contacts_get_version() { return "GMContacts 1.0.0 (linux: unsupported)"; }
#endif
std::string contacts_last_error() { return kMessage; }
void contacts_shutdown() {}
bool contacts_is_supported() { return false; }
bool contacts_picker_is_supported() { return false; }
bool contacts_write_is_enabled() { return false; }
std::int32_t contacts_get_permission(ContactsAccess) { return kPermUnsupported; }
std::int32_t contacts_request_permission(ContactsAccess, const GMFunction& callback) { return unsupported_result(callback, 0); }
std::int32_t contacts_manage_limited_access(const GMFunction& callback) { return unsupported_result(callback, 0); }
std::int32_t contacts_open_settings() { return kUnsupported; }
std::int32_t contacts_pick(std::int32_t, bool, const GMFunction& callback) { return unsupported_result(callback, 1); }
std::int32_t contacts_query(const std::optional<ContactsQuery>&, const GMFunction& callback) { return unsupported_result(callback, 1); }
std::int32_t contacts_get(std::string_view, std::int32_t, const GMFunction& callback) { return unsupported_result(callback, 1); }
std::int32_t contacts_get_thumbnail(std::string_view, bool, const GMFunction& callback) { return unsupported_result(callback, 2); }
std::int32_t contacts_watch(const GMFunction&) { return kUnsupported; }
std::int32_t contacts_unwatch() { return kUnsupported; }
std::int32_t contacts_image_width(std::int32_t) { return kInvalidHandle; }
std::int32_t contacts_image_height(std::int32_t) { return kInvalidHandle; }
std::int32_t contacts_image_read(std::int32_t, GMBuffer, std::int32_t) { return kInvalidHandle; }
std::int32_t contacts_image_free(std::int32_t) { return kInvalidHandle; }
std::int32_t contacts_add(const ContactsInput&, const GMFunction& callback) { return unsupported_result(callback, 3); }
std::int32_t contacts_update(std::string_view, const ContactsInput&, const GMFunction& callback) { return unsupported_result(callback, 3); }
std::int32_t contacts_delete(std::string_view, const GMFunction& callback) { return unsupported_result(callback, 3); }

#endif
