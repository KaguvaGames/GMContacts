// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#import <Foundation/Foundation.h>

#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class ContactsError : std::int32_t
    {
        Ok = 0,
        Unsupported = -1,
        PermissionDenied = -2,
        Busy = -3,
        NotFound = -4,
        InvalidArgument = -5,
        Cancelled = -6,
        NoActivity = -7,
        Failed = -8,
        WriteDisabled = -9,
        InvalidHandle = -10,
        MissingUsageDescription = -11
    };

    enum class ContactsPermission : std::int32_t
    {
        Unsupported = -1,
        NotDetermined = 0,
        Denied = 1,
        Restricted = 2,
        Limited = 3,
        Full = 4
    };

    enum class ContactsAccess : std::int32_t
    {
        Read = 0,
        ReadWrite = 1
    };

    enum class ContactsField : std::int32_t
    {
        Names = 1,
        Phones = 2,
        Emails = 4,
        Addresses = 8,
        Organization = 16,
        Birthday = 32,
        Note = 64,
        Urls = 128,
        Thumbnail = 256,
        Default = 7,
        All = 511
    };

    enum class ContactsChangeType : std::int32_t
    {
        StoreChanged = 0,
        PermissionChanged = 1
    };

}


namespace gm_structs
{
    struct ContactsPhone;
    struct ContactsEmail;
    struct ContactsAddress;
    struct ContactsQuery;
    struct ContactsPermissionResult;
    struct ContactsImageResult;
    struct ContactsWriteResult;
    struct ContactsChangeEvent;
    struct Contact;
    struct ContactsInput;
    struct ContactsResult;

    struct ContactsPhone
    {
        std::string label;
        std::string number;
    };

    struct ContactsEmail
    {
        std::string label;
        std::string address;
    };

    struct ContactsAddress
    {
        std::string label;
        std::string street;
        std::string city;
        std::string region;
        std::string postcode;
        std::string country;
        std::string formatted;
    };

    struct ContactsQuery
    {
        std::optional<std::string> search;
        std::optional<std::int32_t> fields;
        std::optional<std::int32_t> offset;
        std::optional<std::int32_t> limit;
    };

    struct ContactsPermissionResult
    {
        bool success;
        std::int32_t error;
        std::string message;
        std::int32_t permission;
    };

    struct ContactsImageResult
    {
        bool success;
        std::int32_t error;
        std::string message;
        std::int32_t image;
        std::int32_t width;
        std::int32_t height;
    };

    struct ContactsWriteResult
    {
        bool success;
        std::int32_t error;
        std::string message;
        std::string id;
    };

    struct ContactsChangeEvent
    {
        gm_enums::ContactsChangeType type;
        std::int32_t permission;
    };

    struct Contact
    {
        std::string id;
        std::string display_name;
        std::string given_name;
        std::string middle_name;
        std::string family_name;
        std::string name_prefix;
        std::string name_suffix;
        std::string nickname;
        std::string organization;
        std::string job_title;
        std::vector<gm_structs::ContactsPhone> phones;
        std::vector<gm_structs::ContactsEmail> emails;
        std::vector<gm_structs::ContactsAddress> addresses;
        std::vector<std::string> urls;
        std::string birthday;
        std::string note;
        bool has_thumbnail;
        std::int32_t thumbnail;
    };

    struct ContactsInput
    {
        std::optional<std::string> given_name;
        std::optional<std::string> middle_name;
        std::optional<std::string> family_name;
        std::optional<std::string> name_prefix;
        std::optional<std::string> name_suffix;
        std::optional<std::string> nickname;
        std::optional<std::string> organization;
        std::optional<std::string> job_title;
        std::optional<std::vector<gm_structs::ContactsPhone>> phones;
        std::optional<std::vector<gm_structs::ContactsEmail>> emails;
        std::optional<std::vector<gm_structs::ContactsAddress>> addresses;
        std::optional<std::vector<std::string>> urls;
        std::optional<std::string> birthday;
        std::optional<std::string> note;
    };

    struct ContactsResult
    {
        bool success;
        std::int32_t error;
        std::string message;
        bool cancelled;
        std::vector<gm_structs::Contact> contacts;
        std::int32_t total;
        std::int32_t offset;
        bool has_more;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::ContactsPhone>(gm::byteio::IByteWriter& _buf, const gm_structs::ContactsPhone& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.label);
        gm::wire::codec::writeValue(_buf, obj.number);
    }

    template<>
    inline gm_structs::ContactsPhone readValue<gm_structs::ContactsPhone>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ContactsPhone obj;
        obj.label = gm::wire::codec::readValue<std::string>(_buf);
        obj.number = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ContactsEmail>(gm::byteio::IByteWriter& _buf, const gm_structs::ContactsEmail& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.label);
        gm::wire::codec::writeValue(_buf, obj.address);
    }

    template<>
    inline gm_structs::ContactsEmail readValue<gm_structs::ContactsEmail>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ContactsEmail obj;
        obj.label = gm::wire::codec::readValue<std::string>(_buf);
        obj.address = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ContactsAddress>(gm::byteio::IByteWriter& _buf, const gm_structs::ContactsAddress& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.label);
        gm::wire::codec::writeValue(_buf, obj.street);
        gm::wire::codec::writeValue(_buf, obj.city);
        gm::wire::codec::writeValue(_buf, obj.region);
        gm::wire::codec::writeValue(_buf, obj.postcode);
        gm::wire::codec::writeValue(_buf, obj.country);
        gm::wire::codec::writeValue(_buf, obj.formatted);
    }

    template<>
    inline gm_structs::ContactsAddress readValue<gm_structs::ContactsAddress>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ContactsAddress obj;
        obj.label = gm::wire::codec::readValue<std::string>(_buf);
        obj.street = gm::wire::codec::readValue<std::string>(_buf);
        obj.city = gm::wire::codec::readValue<std::string>(_buf);
        obj.region = gm::wire::codec::readValue<std::string>(_buf);
        obj.postcode = gm::wire::codec::readValue<std::string>(_buf);
        obj.country = gm::wire::codec::readValue<std::string>(_buf);
        obj.formatted = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ContactsQuery>(gm::byteio::IByteWriter& _buf, const gm_structs::ContactsQuery& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.search);
        gm::wire::codec::writeValue(_buf, obj.fields);
        gm::wire::codec::writeValue(_buf, obj.offset);
        gm::wire::codec::writeValue(_buf, obj.limit);
    }

    template<>
    inline gm_structs::ContactsQuery readValue<gm_structs::ContactsQuery>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ContactsQuery obj;
        obj.search = gm::wire::codec::readOptional<std::string>(_buf);
        obj.fields = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.offset = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.limit = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ContactsPermissionResult>(gm::byteio::IByteWriter& _buf, const gm_structs::ContactsPermissionResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.permission);
    }

    template<>
    inline gm_structs::ContactsPermissionResult readValue<gm_structs::ContactsPermissionResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ContactsPermissionResult obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.permission = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ContactsImageResult>(gm::byteio::IByteWriter& _buf, const gm_structs::ContactsImageResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.image);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
    }

    template<>
    inline gm_structs::ContactsImageResult readValue<gm_structs::ContactsImageResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ContactsImageResult obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.image = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ContactsWriteResult>(gm::byteio::IByteWriter& _buf, const gm_structs::ContactsWriteResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.id);
    }

    template<>
    inline gm_structs::ContactsWriteResult readValue<gm_structs::ContactsWriteResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ContactsWriteResult obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.id = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ContactsChangeEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::ContactsChangeEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.permission);
    }

    template<>
    inline gm_structs::ContactsChangeEvent readValue<gm_structs::ContactsChangeEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ContactsChangeEvent obj;
        obj.type = gm::wire::codec::readValue<gm_enums::ContactsChangeType>(_buf);
        obj.permission = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::Contact>(gm::byteio::IByteWriter& _buf, const gm_structs::Contact& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.id);
        gm::wire::codec::writeValue(_buf, obj.display_name);
        gm::wire::codec::writeValue(_buf, obj.given_name);
        gm::wire::codec::writeValue(_buf, obj.middle_name);
        gm::wire::codec::writeValue(_buf, obj.family_name);
        gm::wire::codec::writeValue(_buf, obj.name_prefix);
        gm::wire::codec::writeValue(_buf, obj.name_suffix);
        gm::wire::codec::writeValue(_buf, obj.nickname);
        gm::wire::codec::writeValue(_buf, obj.organization);
        gm::wire::codec::writeValue(_buf, obj.job_title);
        gm::wire::codec::writeValue(_buf, obj.phones);
        gm::wire::codec::writeValue(_buf, obj.emails);
        gm::wire::codec::writeValue(_buf, obj.addresses);
        gm::wire::codec::writeValue(_buf, obj.urls);
        gm::wire::codec::writeValue(_buf, obj.birthday);
        gm::wire::codec::writeValue(_buf, obj.note);
        gm::wire::codec::writeValue(_buf, obj.has_thumbnail);
        gm::wire::codec::writeValue(_buf, obj.thumbnail);
    }

    template<>
    inline gm_structs::Contact readValue<gm_structs::Contact>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::Contact obj;
        obj.id = gm::wire::codec::readValue<std::string>(_buf);
        obj.display_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.given_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.middle_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.family_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.name_prefix = gm::wire::codec::readValue<std::string>(_buf);
        obj.name_suffix = gm::wire::codec::readValue<std::string>(_buf);
        obj.nickname = gm::wire::codec::readValue<std::string>(_buf);
        obj.organization = gm::wire::codec::readValue<std::string>(_buf);
        obj.job_title = gm::wire::codec::readValue<std::string>(_buf);
        obj.phones = gm::wire::codec::readVector<gm_structs::ContactsPhone>(_buf);
        obj.emails = gm::wire::codec::readVector<gm_structs::ContactsEmail>(_buf);
        obj.addresses = gm::wire::codec::readVector<gm_structs::ContactsAddress>(_buf);
        obj.urls = gm::wire::codec::readVector<std::string>(_buf);
        obj.birthday = gm::wire::codec::readValue<std::string>(_buf);
        obj.note = gm::wire::codec::readValue<std::string>(_buf);
        obj.has_thumbnail = gm::wire::codec::readValue<bool>(_buf);
        obj.thumbnail = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ContactsInput>(gm::byteio::IByteWriter& _buf, const gm_structs::ContactsInput& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.given_name);
        gm::wire::codec::writeValue(_buf, obj.middle_name);
        gm::wire::codec::writeValue(_buf, obj.family_name);
        gm::wire::codec::writeValue(_buf, obj.name_prefix);
        gm::wire::codec::writeValue(_buf, obj.name_suffix);
        gm::wire::codec::writeValue(_buf, obj.nickname);
        gm::wire::codec::writeValue(_buf, obj.organization);
        gm::wire::codec::writeValue(_buf, obj.job_title);
        gm::wire::codec::writeValue(_buf, obj.phones);
        gm::wire::codec::writeValue(_buf, obj.emails);
        gm::wire::codec::writeValue(_buf, obj.addresses);
        gm::wire::codec::writeValue(_buf, obj.urls);
        gm::wire::codec::writeValue(_buf, obj.birthday);
        gm::wire::codec::writeValue(_buf, obj.note);
    }

    template<>
    inline gm_structs::ContactsInput readValue<gm_structs::ContactsInput>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ContactsInput obj;
        obj.given_name = gm::wire::codec::readOptional<std::string>(_buf);
        obj.middle_name = gm::wire::codec::readOptional<std::string>(_buf);
        obj.family_name = gm::wire::codec::readOptional<std::string>(_buf);
        obj.name_prefix = gm::wire::codec::readOptional<std::string>(_buf);
        obj.name_suffix = gm::wire::codec::readOptional<std::string>(_buf);
        obj.nickname = gm::wire::codec::readOptional<std::string>(_buf);
        obj.organization = gm::wire::codec::readOptional<std::string>(_buf);
        obj.job_title = gm::wire::codec::readOptional<std::string>(_buf);
        obj.phones = gm::wire::codec::readOptional<std::vector<gm_structs::ContactsPhone>>(_buf);
        obj.emails = gm::wire::codec::readOptional<std::vector<gm_structs::ContactsEmail>>(_buf);
        obj.addresses = gm::wire::codec::readOptional<std::vector<gm_structs::ContactsAddress>>(_buf);
        obj.urls = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        obj.birthday = gm::wire::codec::readOptional<std::string>(_buf);
        obj.note = gm::wire::codec::readOptional<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ContactsResult>(gm::byteio::IByteWriter& _buf, const gm_structs::ContactsResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.cancelled);
        gm::wire::codec::writeValue(_buf, obj.contacts);
        gm::wire::codec::writeValue(_buf, obj.total);
        gm::wire::codec::writeValue(_buf, obj.offset);
        gm::wire::codec::writeValue(_buf, obj.has_more);
    }

    template<>
    inline gm_structs::ContactsResult readValue<gm_structs::ContactsResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ContactsResult obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.cancelled = gm::wire::codec::readValue<bool>(_buf);
        obj.contacts = gm::wire::codec::readVector<gm_structs::Contact>(_buf);
        obj.total = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.offset = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.has_more = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::ContactsPhone>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::ContactsEmail>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::ContactsAddress>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::ContactsQuery>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::ContactsPermissionResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::ContactsImageResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::ContactsWriteResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

    template<>
    struct gm_struct_traits<gm_structs::ContactsChangeEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 7;
    };

    template<>
    struct gm_struct_traits<gm_structs::Contact>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 8;
    };

    template<>
    struct gm_struct_traits<gm_structs::ContactsInput>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 9;
    };

    template<>
    struct gm_struct_traits<gm_structs::ContactsResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 10;
    };

}

@protocol GMContactsInterface <NSObject>
- (std::string)contacts_get_version;
- (std::string)contacts_last_error;
- (void)contacts_shutdown;
- (bool)contacts_is_supported;
- (bool)contacts_picker_is_supported;
- (bool)contacts_write_is_enabled;
- (std::int32_t)contacts_get_permission:(gm_enums::ContactsAccess)access;
- (std::int32_t)contacts_request_permission:(gm_enums::ContactsAccess)access callback:(gm::wire::GMFunction)callback;
- (std::int32_t)contacts_manage_limited_access:(gm::wire::GMFunction)callback;
- (std::int32_t)contacts_open_settings;
- (std::int32_t)contacts_pick:(std::int32_t)fields multiple:(bool)multiple callback:(gm::wire::GMFunction)callback;
- (std::int32_t)contacts_query:(std::optional<gm_structs::ContactsQuery>)options callback:(gm::wire::GMFunction)callback;
- (std::int32_t)contacts_get:(std::string_view)id fields:(std::int32_t)fields callback:(gm::wire::GMFunction)callback;
- (std::int32_t)contacts_get_thumbnail:(std::string_view)id full_size:(bool)full_size callback:(gm::wire::GMFunction)callback;
- (std::int32_t)contacts_watch:(gm::wire::GMFunction)callback;
- (std::int32_t)contacts_unwatch;
- (std::int32_t)contacts_image_width:(std::int32_t)image;
- (std::int32_t)contacts_image_height:(std::int32_t)image;
- (std::int32_t)contacts_image_read:(std::int32_t)image buffer:(gm::wire::GMBuffer)buffer offset:(std::int32_t)offset;
- (std::int32_t)contacts_image_free:(std::int32_t)image;
- (std::int32_t)contacts_add:(const gm_structs::ContactsInput&)contact callback:(gm::wire::GMFunction)callback;
- (std::int32_t)contacts_update:(std::string_view)id contact:(const gm_structs::ContactsInput&)contact callback:(gm::wire::GMFunction)callback;
- (std::int32_t)contacts_delete:(std::string_view)id callback:(gm::wire::GMFunction)callback;
@end


@interface GMContactsInternal : NSObject
- (char*)__EXT_NATIVE__contacts_get_version;
- (char*)__EXT_NATIVE__contacts_last_error;
- (double)__EXT_NATIVE__contacts_shutdown;
- (double)__EXT_NATIVE__contacts_is_supported;
- (double)__EXT_NATIVE__contacts_picker_is_supported;
- (double)__EXT_NATIVE__contacts_write_is_enabled;
- (double)__EXT_NATIVE__contacts_get_permission:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__contacts_request_permission:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__contacts_manage_limited_access:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__contacts_open_settings;
- (double)__EXT_NATIVE__contacts_pick:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__contacts_query:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__contacts_get:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__contacts_get_thumbnail:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__contacts_watch:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__contacts_unwatch;
- (double)__EXT_NATIVE__contacts_image_width:(double)image;
- (double)__EXT_NATIVE__contacts_image_height:(double)image;
- (double)__EXT_NATIVE__contacts_image_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__contacts_image_free:(double)image;
- (double)__EXT_NATIVE__contacts_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__contacts_update:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__contacts_delete:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__GMContacts_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMContacts_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end


