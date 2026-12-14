// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMContactsInternal_native.h"
#include "GMContactsInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMContacts_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMContacts_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__contacts_get_version()
{
    static std::string __result;
    __result = contacts_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__contacts_last_error()
{
    static std::string __result;
    __result = contacts_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__contacts_shutdown()
{
    contacts_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__contacts_is_supported()
{
    auto&& __result = contacts_is_supported();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_picker_is_supported()
{
    auto&& __result = contacts_picker_is_supported();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_write_is_enabled()
{
    auto&& __result = contacts_write_is_enabled();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_get_permission(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: access, type: enum ContactsAccess
    gm_enums::ContactsAccess access = gm::wire::codec::readValue<gm_enums::ContactsAccess>(__br);

    auto&& __result = contacts_get_permission(access);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_request_permission(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: access, type: enum ContactsAccess
    gm_enums::ContactsAccess access = gm::wire::codec::readValue<gm_enums::ContactsAccess>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = contacts_request_permission(access, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_manage_limited_access(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = contacts_manage_limited_access(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_open_settings()
{
    auto&& __result = contacts_open_settings();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_pick(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: fields, type: Int32
    std::int32_t fields = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: multiple, type: Bool
    bool multiple = gm::wire::codec::readValue<bool>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = contacts_pick(fields, multiple, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_query(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: options, type: optional<struct ContactsQuery>
    std::optional<gm_structs::ContactsQuery> options = gm::wire::codec::readOptional<gm_structs::ContactsQuery>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = contacts_query(options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_get(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: id, type: String
    std::string_view id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: fields, type: Int32
    std::int32_t fields = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = contacts_get(id, fields, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_get_thumbnail(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: id, type: String
    std::string_view id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: full_size, type: Bool
    bool full_size = gm::wire::codec::readValue<bool>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = contacts_get_thumbnail(id, full_size, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_watch(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = contacts_watch(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_unwatch()
{
    auto&& __result = contacts_unwatch();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_image_width(double image)
{
    auto&& __result = contacts_image_width(static_cast<std::int32_t>(image));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_image_height(double image)
{
    auto&& __result = contacts_image_height(static_cast<std::int32_t>(image));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_image_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: image, type: Int32
    std::int32_t image = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = contacts_image_read(image, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_image_free(double image)
{
    auto&& __result = contacts_image_free(static_cast<std::int32_t>(image));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_add(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: contact, type: struct ContactsInput
    gm_structs::ContactsInput contact = gm::wire::codec::readValue<gm_structs::ContactsInput>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = contacts_add(contact, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_update(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: id, type: String
    std::string_view id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: contact, type: struct ContactsInput
    gm_structs::ContactsInput contact = gm::wire::codec::readValue<gm_structs::ContactsInput>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = contacts_update(id, contact, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__contacts_delete(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: id, type: String
    std::string_view id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = contacts_delete(id, callback);
    return static_cast<double>(__result);
}

