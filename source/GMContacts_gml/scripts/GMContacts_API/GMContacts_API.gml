// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum ContactsError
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
}

enum ContactsPermission
{
    Unsupported = -1,
    NotDetermined = 0,
    Denied = 1,
    Restricted = 2,
    Limited = 3,
    Full = 4
}

enum ContactsAccess
{
    Read = 0,
    ReadWrite = 1
}

enum ContactsField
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
}

enum ContactsChangeType
{
    StoreChanged = 0,
    PermissionChanged = 1
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.ContactsPhone}
 */
function ContactsPhone() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 300812460;

    self.label = undefined;
    self.number = undefined;

}

/**
 * @returns {Struct.ContactsEmail}
 */
function ContactsEmail() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1541177048;

    self.label = undefined;
    self.address = undefined;

}

/**
 * @returns {Struct.ContactsAddress}
 */
function ContactsAddress() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3047915088;

    self.label = undefined;
    self.street = undefined;
    self.city = undefined;
    self.region = undefined;
    self.postcode = undefined;
    self.country = undefined;
    self.formatted = undefined;

}

/**
 * @returns {Struct.ContactsQuery}
 */
function ContactsQuery() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3564550356;

    self.search = undefined;
    self.fields = undefined;
    self.offset = undefined;
    self.limit = undefined;

}

/**
 * @returns {Struct.ContactsPermissionResult}
 */
function ContactsPermissionResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1480856110;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.permission = undefined;

}

/**
 * @returns {Struct.ContactsImageResult}
 */
function ContactsImageResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3856674300;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.image = undefined;
    self.width = undefined;
    self.height = undefined;

}

/**
 * @returns {Struct.ContactsWriteResult}
 */
function ContactsWriteResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 238014118;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.id = undefined;

}

/**
 * @returns {Struct.ContactsChangeEvent}
 */
function ContactsChangeEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2953559504;

    self.type = undefined;
    self.permission = undefined;

}

/**
 * @returns {Struct.Contact}
 */
function Contact() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1940690115;

    self.id = undefined;
    self.display_name = undefined;
    self.given_name = undefined;
    self.middle_name = undefined;
    self.family_name = undefined;
    self.name_prefix = undefined;
    self.name_suffix = undefined;
    self.nickname = undefined;
    self.organization = undefined;
    self.job_title = undefined;
    self.phones = undefined;
    self.emails = undefined;
    self.addresses = undefined;
    self.urls = undefined;
    self.birthday = undefined;
    self.note = undefined;
    self.has_thumbnail = undefined;
    self.thumbnail = undefined;

}

/**
 * @returns {Struct.ContactsInput}
 */
function ContactsInput() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1548640788;

    self.given_name = undefined;
    self.middle_name = undefined;
    self.family_name = undefined;
    self.name_prefix = undefined;
    self.name_suffix = undefined;
    self.nickname = undefined;
    self.organization = undefined;
    self.job_title = undefined;
    self.phones = undefined;
    self.emails = undefined;
    self.addresses = undefined;
    self.urls = undefined;
    self.birthday = undefined;
    self.note = undefined;

}

/**
 * @returns {Struct.ContactsResult}
 */
function ContactsResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 155940361;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.cancelled = undefined;
    self.contacts = undefined;
    self.total = undefined;
    self.offset = undefined;
    self.has_more = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __ContactsPhone_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ContactsPhone} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ContactsPhone_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: label, type: String
        if (!is_string(self.label)) show_error($"{_where} :: self.label expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.label));
        buffer_write(_buffer, buffer_string, self.label);

        // field: number, type: String
        if (!is_string(self.number)) show_error($"{_where} :: self.number expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.number));
        buffer_write(_buffer, buffer_string, self.number);

    }
}

/**
 * @func __ContactsPhone_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ContactsPhone}
 * @ignore
 */
function __ContactsPhone_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ContactsPhone();
    with (_inst)
    {
        // field: label, type: String
        buffer_read(_buffer, buffer_u32);
        self.label = buffer_read(_buffer, buffer_string);

        // field: number, type: String
        buffer_read(_buffer, buffer_u32);
        self.number = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __ContactsEmail_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ContactsEmail} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ContactsEmail_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: label, type: String
        if (!is_string(self.label)) show_error($"{_where} :: self.label expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.label));
        buffer_write(_buffer, buffer_string, self.label);

        // field: address, type: String
        if (!is_string(self.address)) show_error($"{_where} :: self.address expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.address));
        buffer_write(_buffer, buffer_string, self.address);

    }
}

/**
 * @func __ContactsEmail_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ContactsEmail}
 * @ignore
 */
function __ContactsEmail_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ContactsEmail();
    with (_inst)
    {
        // field: label, type: String
        buffer_read(_buffer, buffer_u32);
        self.label = buffer_read(_buffer, buffer_string);

        // field: address, type: String
        buffer_read(_buffer, buffer_u32);
        self.address = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __ContactsAddress_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ContactsAddress} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ContactsAddress_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: label, type: String
        if (!is_string(self.label)) show_error($"{_where} :: self.label expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.label));
        buffer_write(_buffer, buffer_string, self.label);

        // field: street, type: String
        if (!is_string(self.street)) show_error($"{_where} :: self.street expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.street));
        buffer_write(_buffer, buffer_string, self.street);

        // field: city, type: String
        if (!is_string(self.city)) show_error($"{_where} :: self.city expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.city));
        buffer_write(_buffer, buffer_string, self.city);

        // field: region, type: String
        if (!is_string(self.region)) show_error($"{_where} :: self.region expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.region));
        buffer_write(_buffer, buffer_string, self.region);

        // field: postcode, type: String
        if (!is_string(self.postcode)) show_error($"{_where} :: self.postcode expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.postcode));
        buffer_write(_buffer, buffer_string, self.postcode);

        // field: country, type: String
        if (!is_string(self.country)) show_error($"{_where} :: self.country expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.country));
        buffer_write(_buffer, buffer_string, self.country);

        // field: formatted, type: String
        if (!is_string(self.formatted)) show_error($"{_where} :: self.formatted expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.formatted));
        buffer_write(_buffer, buffer_string, self.formatted);

    }
}

/**
 * @func __ContactsAddress_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ContactsAddress}
 * @ignore
 */
function __ContactsAddress_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ContactsAddress();
    with (_inst)
    {
        // field: label, type: String
        buffer_read(_buffer, buffer_u32);
        self.label = buffer_read(_buffer, buffer_string);

        // field: street, type: String
        buffer_read(_buffer, buffer_u32);
        self.street = buffer_read(_buffer, buffer_string);

        // field: city, type: String
        buffer_read(_buffer, buffer_u32);
        self.city = buffer_read(_buffer, buffer_string);

        // field: region, type: String
        buffer_read(_buffer, buffer_u32);
        self.region = buffer_read(_buffer, buffer_string);

        // field: postcode, type: String
        buffer_read(_buffer, buffer_u32);
        self.postcode = buffer_read(_buffer, buffer_string);

        // field: country, type: String
        buffer_read(_buffer, buffer_u32);
        self.country = buffer_read(_buffer, buffer_string);

        // field: formatted, type: String
        buffer_read(_buffer, buffer_u32);
        self.formatted = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __ContactsQuery_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ContactsQuery} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ContactsQuery_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: search, type: optional<String>
        if (is_undefined(self.search))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.search)) show_error($"{_where} :: self.search expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.search));
            buffer_write(_buffer, buffer_string, self.search);
        }

        // field: fields, type: optional<Int32>
        if (is_undefined(self.fields))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.fields)) show_error($"{_where} :: self.fields expected number", true);
            buffer_write(_buffer, buffer_s32, self.fields);
        }

        // field: offset, type: optional<Int32>
        if (is_undefined(self.offset))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.offset)) show_error($"{_where} :: self.offset expected number", true);
            buffer_write(_buffer, buffer_s32, self.offset);
        }

        // field: limit, type: optional<Int32>
        if (is_undefined(self.limit))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.limit)) show_error($"{_where} :: self.limit expected number", true);
            buffer_write(_buffer, buffer_s32, self.limit);
        }

    }
}

/**
 * @func __ContactsQuery_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ContactsQuery}
 * @ignore
 */
function __ContactsQuery_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ContactsQuery();
    with (_inst)
    {
        // field: search, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.search = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.search = undefined;
        }

        // field: fields, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.fields = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.fields = undefined;
        }

        // field: offset, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.offset = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.offset = undefined;
        }

        // field: limit, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.limit = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.limit = undefined;
        }

    }

    return _inst;
}

/**
 * @func __ContactsPermissionResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ContactsPermissionResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ContactsPermissionResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: permission, type: Int32
        if (!is_numeric(self.permission)) show_error($"{_where} :: self.permission expected number", true);
        buffer_write(_buffer, buffer_s32, self.permission);

    }
}

/**
 * @func __ContactsPermissionResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ContactsPermissionResult}
 * @ignore
 */
function __ContactsPermissionResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ContactsPermissionResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: permission, type: Int32
        self.permission = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __ContactsImageResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ContactsImageResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ContactsImageResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: image, type: Int32
        if (!is_numeric(self.image)) show_error($"{_where} :: self.image expected number", true);
        buffer_write(_buffer, buffer_s32, self.image);

        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

    }
}

/**
 * @func __ContactsImageResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ContactsImageResult}
 * @ignore
 */
function __ContactsImageResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ContactsImageResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: image, type: Int32
        self.image = buffer_read(_buffer, buffer_s32);

        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __ContactsWriteResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ContactsWriteResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ContactsWriteResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: id, type: String
        if (!is_string(self.id)) show_error($"{_where} :: self.id expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.id));
        buffer_write(_buffer, buffer_string, self.id);

    }
}

/**
 * @func __ContactsWriteResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ContactsWriteResult}
 * @ignore
 */
function __ContactsWriteResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ContactsWriteResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: id, type: String
        buffer_read(_buffer, buffer_u32);
        self.id = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __ContactsChangeEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ContactsChangeEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ContactsChangeEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: type, type: enum ContactsChangeType

        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: permission, type: Int32
        if (!is_numeric(self.permission)) show_error($"{_where} :: self.permission expected number", true);
        buffer_write(_buffer, buffer_s32, self.permission);

    }
}

/**
 * @func __ContactsChangeEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ContactsChangeEvent}
 * @ignore
 */
function __ContactsChangeEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ContactsChangeEvent();
    with (_inst)
    {
        // field: type, type: enum ContactsChangeType
        self.type = buffer_read(_buffer, buffer_s32);

        // field: permission, type: Int32
        self.permission = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __Contact_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.Contact} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __Contact_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: id, type: String
        if (!is_string(self.id)) show_error($"{_where} :: self.id expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.id));
        buffer_write(_buffer, buffer_string, self.id);

        // field: display_name, type: String
        if (!is_string(self.display_name)) show_error($"{_where} :: self.display_name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.display_name));
        buffer_write(_buffer, buffer_string, self.display_name);

        // field: given_name, type: String
        if (!is_string(self.given_name)) show_error($"{_where} :: self.given_name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.given_name));
        buffer_write(_buffer, buffer_string, self.given_name);

        // field: middle_name, type: String
        if (!is_string(self.middle_name)) show_error($"{_where} :: self.middle_name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.middle_name));
        buffer_write(_buffer, buffer_string, self.middle_name);

        // field: family_name, type: String
        if (!is_string(self.family_name)) show_error($"{_where} :: self.family_name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.family_name));
        buffer_write(_buffer, buffer_string, self.family_name);

        // field: name_prefix, type: String
        if (!is_string(self.name_prefix)) show_error($"{_where} :: self.name_prefix expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name_prefix));
        buffer_write(_buffer, buffer_string, self.name_prefix);

        // field: name_suffix, type: String
        if (!is_string(self.name_suffix)) show_error($"{_where} :: self.name_suffix expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name_suffix));
        buffer_write(_buffer, buffer_string, self.name_suffix);

        // field: nickname, type: String
        if (!is_string(self.nickname)) show_error($"{_where} :: self.nickname expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.nickname));
        buffer_write(_buffer, buffer_string, self.nickname);

        // field: organization, type: String
        if (!is_string(self.organization)) show_error($"{_where} :: self.organization expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.organization));
        buffer_write(_buffer, buffer_string, self.organization);

        // field: job_title, type: String
        if (!is_string(self.job_title)) show_error($"{_where} :: self.job_title expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.job_title));
        buffer_write(_buffer, buffer_string, self.job_title);

        // field: phones, type: struct ContactsPhone[]
        if (!is_array(self.phones)) show_error($"{_where} :: self.phones expected array", true);
        var __length__ = array_length(self.phones);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.phones[_i].__uid != 300812460) show_error($"{_where} :: self.phones[_i] expected ContactsPhone", true);
            __ContactsPhone_encode(self.phones[_i], _buffer, buffer_tell(_buffer), _where);
        }

        // field: emails, type: struct ContactsEmail[]
        if (!is_array(self.emails)) show_error($"{_where} :: self.emails expected array", true);
        var __length__ = array_length(self.emails);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.emails[_i].__uid != 1541177048) show_error($"{_where} :: self.emails[_i] expected ContactsEmail", true);
            __ContactsEmail_encode(self.emails[_i], _buffer, buffer_tell(_buffer), _where);
        }

        // field: addresses, type: struct ContactsAddress[]
        if (!is_array(self.addresses)) show_error($"{_where} :: self.addresses expected array", true);
        var __length__ = array_length(self.addresses);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.addresses[_i].__uid != 3047915088) show_error($"{_where} :: self.addresses[_i] expected ContactsAddress", true);
            __ContactsAddress_encode(self.addresses[_i], _buffer, buffer_tell(_buffer), _where);
        }

        // field: urls, type: String[]
        if (!is_array(self.urls)) show_error($"{_where} :: self.urls expected array", true);
        var __length__ = array_length(self.urls);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_string(self.urls[_i])) show_error($"{_where} :: self.urls[_i] expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.urls[_i]));
            buffer_write(_buffer, buffer_string, self.urls[_i]);
        }

        // field: birthday, type: String
        if (!is_string(self.birthday)) show_error($"{_where} :: self.birthday expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.birthday));
        buffer_write(_buffer, buffer_string, self.birthday);

        // field: note, type: String
        if (!is_string(self.note)) show_error($"{_where} :: self.note expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.note));
        buffer_write(_buffer, buffer_string, self.note);

        // field: has_thumbnail, type: Bool
        if (!is_bool(self.has_thumbnail)) show_error($"{_where} :: self.has_thumbnail expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_thumbnail);

        // field: thumbnail, type: Int32
        if (!is_numeric(self.thumbnail)) show_error($"{_where} :: self.thumbnail expected number", true);
        buffer_write(_buffer, buffer_s32, self.thumbnail);

    }
}

/**
 * @func __Contact_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.Contact}
 * @ignore
 */
function __Contact_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new Contact();
    with (_inst)
    {
        // field: id, type: String
        buffer_read(_buffer, buffer_u32);
        self.id = buffer_read(_buffer, buffer_string);

        // field: display_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.display_name = buffer_read(_buffer, buffer_string);

        // field: given_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.given_name = buffer_read(_buffer, buffer_string);

        // field: middle_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.middle_name = buffer_read(_buffer, buffer_string);

        // field: family_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.family_name = buffer_read(_buffer, buffer_string);

        // field: name_prefix, type: String
        buffer_read(_buffer, buffer_u32);
        self.name_prefix = buffer_read(_buffer, buffer_string);

        // field: name_suffix, type: String
        buffer_read(_buffer, buffer_u32);
        self.name_suffix = buffer_read(_buffer, buffer_string);

        // field: nickname, type: String
        buffer_read(_buffer, buffer_u32);
        self.nickname = buffer_read(_buffer, buffer_string);

        // field: organization, type: String
        buffer_read(_buffer, buffer_u32);
        self.organization = buffer_read(_buffer, buffer_string);

        // field: job_title, type: String
        buffer_read(_buffer, buffer_u32);
        self.job_title = buffer_read(_buffer, buffer_string);

        // field: phones, type: struct ContactsPhone[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.phones = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.phones[_i] = __ContactsPhone_decode(_buffer, buffer_tell(_buffer));
        }

        // field: emails, type: struct ContactsEmail[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.emails = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.emails[_i] = __ContactsEmail_decode(_buffer, buffer_tell(_buffer));
        }

        // field: addresses, type: struct ContactsAddress[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.addresses = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.addresses[_i] = __ContactsAddress_decode(_buffer, buffer_tell(_buffer));
        }

        // field: urls, type: String[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.urls = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            buffer_read(_buffer, buffer_u32);
            self.urls[_i] = buffer_read(_buffer, buffer_string);
        }

        // field: birthday, type: String
        buffer_read(_buffer, buffer_u32);
        self.birthday = buffer_read(_buffer, buffer_string);

        // field: note, type: String
        buffer_read(_buffer, buffer_u32);
        self.note = buffer_read(_buffer, buffer_string);

        // field: has_thumbnail, type: Bool
        self.has_thumbnail = bool(buffer_read(_buffer, buffer_bool));

        // field: thumbnail, type: Int32
        self.thumbnail = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __ContactsInput_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ContactsInput} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ContactsInput_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: given_name, type: optional<String>
        if (is_undefined(self.given_name))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.given_name)) show_error($"{_where} :: self.given_name expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.given_name));
            buffer_write(_buffer, buffer_string, self.given_name);
        }

        // field: middle_name, type: optional<String>
        if (is_undefined(self.middle_name))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.middle_name)) show_error($"{_where} :: self.middle_name expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.middle_name));
            buffer_write(_buffer, buffer_string, self.middle_name);
        }

        // field: family_name, type: optional<String>
        if (is_undefined(self.family_name))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.family_name)) show_error($"{_where} :: self.family_name expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.family_name));
            buffer_write(_buffer, buffer_string, self.family_name);
        }

        // field: name_prefix, type: optional<String>
        if (is_undefined(self.name_prefix))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.name_prefix)) show_error($"{_where} :: self.name_prefix expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.name_prefix));
            buffer_write(_buffer, buffer_string, self.name_prefix);
        }

        // field: name_suffix, type: optional<String>
        if (is_undefined(self.name_suffix))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.name_suffix)) show_error($"{_where} :: self.name_suffix expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.name_suffix));
            buffer_write(_buffer, buffer_string, self.name_suffix);
        }

        // field: nickname, type: optional<String>
        if (is_undefined(self.nickname))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.nickname)) show_error($"{_where} :: self.nickname expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.nickname));
            buffer_write(_buffer, buffer_string, self.nickname);
        }

        // field: organization, type: optional<String>
        if (is_undefined(self.organization))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.organization)) show_error($"{_where} :: self.organization expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.organization));
            buffer_write(_buffer, buffer_string, self.organization);
        }

        // field: job_title, type: optional<String>
        if (is_undefined(self.job_title))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.job_title)) show_error($"{_where} :: self.job_title expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.job_title));
            buffer_write(_buffer, buffer_string, self.job_title);
        }

        // field: phones, type: optional<struct ContactsPhone[]>
        if (is_undefined(self.phones))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.phones)) show_error($"{_where} :: self.phones expected array", true);
            var __length__ = array_length(self.phones);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (self.phones[_i].__uid != 300812460) show_error($"{_where} :: self.phones[_i] expected ContactsPhone", true);
                __ContactsPhone_encode(self.phones[_i], _buffer, buffer_tell(_buffer), _where);
            }
        }

        // field: emails, type: optional<struct ContactsEmail[]>
        if (is_undefined(self.emails))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.emails)) show_error($"{_where} :: self.emails expected array", true);
            var __length__ = array_length(self.emails);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (self.emails[_i].__uid != 1541177048) show_error($"{_where} :: self.emails[_i] expected ContactsEmail", true);
                __ContactsEmail_encode(self.emails[_i], _buffer, buffer_tell(_buffer), _where);
            }
        }

        // field: addresses, type: optional<struct ContactsAddress[]>
        if (is_undefined(self.addresses))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.addresses)) show_error($"{_where} :: self.addresses expected array", true);
            var __length__ = array_length(self.addresses);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (self.addresses[_i].__uid != 3047915088) show_error($"{_where} :: self.addresses[_i] expected ContactsAddress", true);
                __ContactsAddress_encode(self.addresses[_i], _buffer, buffer_tell(_buffer), _where);
            }
        }

        // field: urls, type: optional<String[]>
        if (is_undefined(self.urls))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.urls)) show_error($"{_where} :: self.urls expected array", true);
            var __length__ = array_length(self.urls);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.urls[_i])) show_error($"{_where} :: self.urls[_i] expected string", true);
                buffer_write(_buffer, buffer_u32, string_byte_length(self.urls[_i]));
                buffer_write(_buffer, buffer_string, self.urls[_i]);
            }
        }

        // field: birthday, type: optional<String>
        if (is_undefined(self.birthday))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.birthday)) show_error($"{_where} :: self.birthday expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.birthday));
            buffer_write(_buffer, buffer_string, self.birthday);
        }

        // field: note, type: optional<String>
        if (is_undefined(self.note))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.note)) show_error($"{_where} :: self.note expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.note));
            buffer_write(_buffer, buffer_string, self.note);
        }

    }
}

/**
 * @func __ContactsInput_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ContactsInput}
 * @ignore
 */
function __ContactsInput_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ContactsInput();
    with (_inst)
    {
        // field: given_name, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.given_name = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.given_name = undefined;
        }

        // field: middle_name, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.middle_name = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.middle_name = undefined;
        }

        // field: family_name, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.family_name = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.family_name = undefined;
        }

        // field: name_prefix, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.name_prefix = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.name_prefix = undefined;
        }

        // field: name_suffix, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.name_suffix = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.name_suffix = undefined;
        }

        // field: nickname, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.nickname = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.nickname = undefined;
        }

        // field: organization, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.organization = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.organization = undefined;
        }

        // field: job_title, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.job_title = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.job_title = undefined;
        }

        // field: phones, type: optional<struct ContactsPhone[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.phones = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                self.phones[_i] = __ContactsPhone_decode(_buffer, buffer_tell(_buffer));
            }
        }
        else
        {
            self.phones = undefined;
        }

        // field: emails, type: optional<struct ContactsEmail[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.emails = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                self.emails[_i] = __ContactsEmail_decode(_buffer, buffer_tell(_buffer));
            }
        }
        else
        {
            self.emails = undefined;
        }

        // field: addresses, type: optional<struct ContactsAddress[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.addresses = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                self.addresses[_i] = __ContactsAddress_decode(_buffer, buffer_tell(_buffer));
            }
        }
        else
        {
            self.addresses = undefined;
        }

        // field: urls, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.urls = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.urls[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.urls = undefined;
        }

        // field: birthday, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.birthday = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.birthday = undefined;
        }

        // field: note, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.note = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.note = undefined;
        }

    }

    return _inst;
}

/**
 * @func __ContactsResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ContactsResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ContactsResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: cancelled, type: Bool
        if (!is_bool(self.cancelled)) show_error($"{_where} :: self.cancelled expected bool", true);
        buffer_write(_buffer, buffer_bool, self.cancelled);

        // field: contacts, type: struct Contact[]
        if (!is_array(self.contacts)) show_error($"{_where} :: self.contacts expected array", true);
        var __length__ = array_length(self.contacts);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.contacts[_i].__uid != 1940690115) show_error($"{_where} :: self.contacts[_i] expected Contact", true);
            __Contact_encode(self.contacts[_i], _buffer, buffer_tell(_buffer), _where);
        }

        // field: total, type: Int32
        if (!is_numeric(self.total)) show_error($"{_where} :: self.total expected number", true);
        buffer_write(_buffer, buffer_s32, self.total);

        // field: offset, type: Int32
        if (!is_numeric(self.offset)) show_error($"{_where} :: self.offset expected number", true);
        buffer_write(_buffer, buffer_s32, self.offset);

        // field: has_more, type: Bool
        if (!is_bool(self.has_more)) show_error($"{_where} :: self.has_more expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_more);

    }
}

/**
 * @func __ContactsResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ContactsResult}
 * @ignore
 */
function __ContactsResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ContactsResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: cancelled, type: Bool
        self.cancelled = bool(buffer_read(_buffer, buffer_bool));

        // field: contacts, type: struct Contact[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.contacts = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.contacts[_i] = __Contact_decode(_buffer, buffer_tell(_buffer));
        }

        // field: total, type: Int32
        self.total = buffer_read(_buffer, buffer_s32);

        // field: offset, type: Int32
        self.offset = buffer_read(_buffer, buffer_s32);

        // field: has_more, type: Bool
        self.has_more = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function contacts_get_version (no wrapper is required)


// Skipping function contacts_last_error (no wrapper is required)


// Skipping function contacts_shutdown (no wrapper is required)


// Skipping function contacts_is_supported (no wrapper is required)


// Skipping function contacts_picker_is_supported (no wrapper is required)


// Skipping function contacts_write_is_enabled (no wrapper is required)


/**
 * @param {Enum.ContactsAccess} _access
 * @returns {Real}
 */
function contacts_get_permission(_access)
{
    var __available__ = __GMContacts_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _access, type: enum ContactsAccess

    if (!is_numeric(_access)) show_error($"{_GMFUNCTION_} :: _access expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _access);

    var __return_value__ = __contacts_get_permission(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Enum.ContactsAccess} _access
 * @param {Function} _callback
 * @returns {Real}
 */
function contacts_request_permission(_access, _callback)
{
    var __available__ = __GMContacts_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMContacts_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _access, type: enum ContactsAccess

    if (!is_numeric(_access)) show_error($"{_GMFUNCTION_} :: _access expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _access);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __contacts_request_permission(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _callback
 * @returns {Real}
 */
function contacts_manage_limited_access(_callback)
{
    var __available__ = __GMContacts_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMContacts_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __contacts_manage_limited_access(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function contacts_open_settings (no wrapper is required)


/**
 * @param {Real} _fields
 * @param {Bool} _multiple
 * @param {Function} _callback
 * @returns {Real}
 */
function contacts_pick(_fields, _multiple, _callback)
{
    var __available__ = __GMContacts_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMContacts_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _fields, type: Int32
    if (!is_numeric(_fields)) show_error($"{_GMFUNCTION_} :: _fields expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _fields);

    // param: _multiple, type: Bool
    if (!is_bool(_multiple)) show_error($"{_GMFUNCTION_} :: _multiple expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _multiple);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __contacts_pick(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Struct.ContactsQuery} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function contacts_query(_options, _callback)
{
    var __available__ = __GMContacts_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMContacts_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _options, type: optional<struct ContactsQuery>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 3564550356) show_error($"{_GMFUNCTION_} :: _options expected ContactsQuery", true);
        __ContactsQuery_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __contacts_query(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _id
 * @param {Real} _fields
 * @param {Function} _callback
 * @returns {Real}
 */
function contacts_get(_id, _fields, _callback)
{
    var __available__ = __GMContacts_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMContacts_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _id, type: String
    if (!is_string(_id)) show_error($"{_GMFUNCTION_} :: _id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_id));
    buffer_write(__args_buffer__, buffer_string, _id);

    // param: _fields, type: Int32
    if (!is_numeric(_fields)) show_error($"{_GMFUNCTION_} :: _fields expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _fields);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __contacts_get(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _id
 * @param {Bool} _full_size
 * @param {Function} _callback
 * @returns {Real}
 */
function contacts_get_thumbnail(_id, _full_size, _callback)
{
    var __available__ = __GMContacts_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMContacts_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _id, type: String
    if (!is_string(_id)) show_error($"{_GMFUNCTION_} :: _id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_id));
    buffer_write(__args_buffer__, buffer_string, _id);

    // param: _full_size, type: Bool
    if (!is_bool(_full_size)) show_error($"{_GMFUNCTION_} :: _full_size expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _full_size);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __contacts_get_thumbnail(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _callback
 * @returns {Real}
 */
function contacts_watch(_callback)
{
    var __available__ = __GMContacts_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMContacts_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __contacts_watch(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function contacts_unwatch (no wrapper is required)


// Skipping function contacts_image_width (no wrapper is required)


// Skipping function contacts_image_height (no wrapper is required)


/**
 * @param {Real} _image
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function contacts_image_read(_image, _buffer, _offset)
{
    var __available__ = __GMContacts_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _image, type: Int32
    if (!is_numeric(_image)) show_error($"{_GMFUNCTION_} :: _image expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _image);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMContacts_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __contacts_image_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function contacts_image_free (no wrapper is required)


/**
 * @param {Struct.ContactsInput} _contact
 * @param {Function} _callback
 * @returns {Real}
 */
function contacts_add(_contact, _callback)
{
    var __available__ = __GMContacts_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMContacts_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _contact, type: struct ContactsInput
    if (_contact.__uid != 1548640788) show_error($"{_GMFUNCTION_} :: _contact expected ContactsInput", true);
    __ContactsInput_encode(_contact, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __contacts_add(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _id
 * @param {Struct.ContactsInput} _contact
 * @param {Function} _callback
 * @returns {Real}
 */
function contacts_update(_id, _contact, _callback)
{
    var __available__ = __GMContacts_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMContacts_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _id, type: String
    if (!is_string(_id)) show_error($"{_GMFUNCTION_} :: _id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_id));
    buffer_write(__args_buffer__, buffer_string, _id);

    // param: _contact, type: struct ContactsInput
    if (_contact.__uid != 1548640788) show_error($"{_GMFUNCTION_} :: _contact expected ContactsInput", true);
    __ContactsInput_encode(_contact, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __contacts_update(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _id
 * @param {Function} _callback
 * @returns {Real}
 */
function contacts_delete(_id, _callback)
{
    var __available__ = __GMContacts_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMContacts_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _id, type: String
    if (!is_string(_id)) show_error($"{_GMFUNCTION_} :: _id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_id));
    buffer_write(__args_buffer__, buffer_string, _id);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __contacts_delete(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMContacts_get_decoders()
{
    static __decoders__ = [
        __ContactsPhone_decode,
        __ContactsEmail_decode,
        __ContactsAddress_decode,
        __ContactsQuery_decode,
        __ContactsPermissionResult_decode,
        __ContactsImageResult_decode,
        __ContactsWriteResult_decode,
        __ContactsChangeEvent_decode,
        __Contact_decode,
        __ContactsInput_decode,
        __ContactsResult_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMContacts_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMContacts_invocation_handler, __GMContacts_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMContacts_is_available()
{
    static __available__ = extension_exists("GMContacts");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export ContactsError, ContactsPermission, ContactsAccess, ContactsField, ContactsChangeType, ContactsPhone, ContactsEmail, ContactsAddress, ContactsQuery, ContactsPermissionResult, ContactsImageResult, ContactsWriteResult, ContactsChangeEvent, Contact, ContactsInput, ContactsResult, contacts_get_permission, contacts_request_permission, contacts_manage_limited_access, contacts_pick, contacts_query, contacts_get, contacts_get_thumbnail, contacts_watch, contacts_image_read, contacts_add, contacts_update, contacts_delete
