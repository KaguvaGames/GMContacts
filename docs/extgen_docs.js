/**
 * @function_partial contacts_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial contacts_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial contacts_shutdown
 * @function_end
 */

/**
 * @function_partial contacts_is_supported
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial contacts_picker_is_supported
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial contacts_write_is_enabled
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial contacts_get_permission
 * @param {Enum.ContactsAccess} access
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_request_permission
 * @param {Enum.ContactsAccess} access
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_manage_limited_access
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_open_settings
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_pick
 * @param {Real} fields
 * @param {Bool} multiple
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_query
 * @param {Struct.ContactsQuery} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_get
 * @param {String} id
 * @param {Real} fields
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_get_thumbnail
 * @param {String} id
 * @param {Bool} full_size
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_watch
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_unwatch
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_image_width
 * @param {Real} image
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_image_height
 * @param {Real} image
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_image_read
 * @param {Real} image
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_image_free
 * @param {Real} image
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_add
 * @param {Struct.ContactsInput} contact
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_update
 * @param {String} id
 * @param {Struct.ContactsInput} contact
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial contacts_delete
 * @param {String} id
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial ContactsPhone
 * @member {String} label
 * @member {String} number
 * @struct_end
 */

/**
 * @struct_partial ContactsEmail
 * @member {String} label
 * @member {String} address
 * @struct_end
 */

/**
 * @struct_partial ContactsAddress
 * @member {String} label
 * @member {String} street
 * @member {String} city
 * @member {String} region
 * @member {String} postcode
 * @member {String} country
 * @member {String} formatted
 * @struct_end
 */

/**
 * @struct_partial ContactsQuery
 * @member {String} [search]
 * @member {Real} [fields]
 * @member {Real} [offset]
 * @member {Real} [limit]
 * @struct_end
 */

/**
 * @struct_partial ContactsPermissionResult
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {Real} permission
 * @struct_end
 */

/**
 * @struct_partial ContactsImageResult
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {Real} image
 * @member {Real} width
 * @member {Real} height
 * @struct_end
 */

/**
 * @struct_partial ContactsWriteResult
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {String} id
 * @struct_end
 */

/**
 * @struct_partial ContactsChangeEvent
 * @member {Enum.ContactsChangeType} type
 * @member {Real} permission
 * @struct_end
 */

/**
 * @struct_partial Contact
 * @member {String} id
 * @member {String} display_name
 * @member {String} given_name
 * @member {String} middle_name
 * @member {String} family_name
 * @member {String} name_prefix
 * @member {String} name_suffix
 * @member {String} nickname
 * @member {String} organization
 * @member {String} job_title
 * @member {Array[Struct.ContactsPhone]} phones
 * @member {Array[Struct.ContactsEmail]} emails
 * @member {Array[Struct.ContactsAddress]} addresses
 * @member {Array[String]} urls
 * @member {String} birthday
 * @member {String} note
 * @member {Bool} has_thumbnail
 * @member {Real} thumbnail
 * @struct_end
 */

/**
 * @struct_partial ContactsInput
 * @member {String} [given_name]
 * @member {String} [middle_name]
 * @member {String} [family_name]
 * @member {String} [name_prefix]
 * @member {String} [name_suffix]
 * @member {String} [nickname]
 * @member {String} [organization]
 * @member {String} [job_title]
 * @member {Array[Struct.ContactsPhone]} [phones]
 * @member {Array[Struct.ContactsEmail]} [emails]
 * @member {Array[Struct.ContactsAddress]} [addresses]
 * @member {Array[String]} [urls]
 * @member {String} [birthday]
 * @member {String} [note]
 * @struct_end
 */

/**
 * @struct_partial ContactsResult
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {Bool} cancelled
 * @member {Array[Struct.Contact]} contacts
 * @member {Real} total
 * @member {Real} offset
 * @member {Bool} has_more
 * @struct_end
 */

/**
 * @enum_partial ContactsError
 * @member Ok
 * @member Unsupported
 * @member PermissionDenied
 * @member Busy
 * @member NotFound
 * @member InvalidArgument
 * @member Cancelled
 * @member NoActivity
 * @member Failed
 * @member WriteDisabled
 * @member InvalidHandle
 * @member MissingUsageDescription
 * @enum_end
 */

/**
 * @enum_partial ContactsPermission
 * @member Unsupported
 * @member NotDetermined
 * @member Denied
 * @member Restricted
 * @member Limited
 * @member Full
 * @enum_end
 */

/**
 * @enum_partial ContactsAccess
 * @member Read
 * @member ReadWrite
 * @enum_end
 */

/**
 * @enum_partial ContactsField
 * @member Names
 * @member Phones
 * @member Emails
 * @member Addresses
 * @member Organization
 * @member Birthday
 * @member Note
 * @member Urls
 * @member Thumbnail
 * @member Default
 * @member All
 * @enum_end
 */

/**
 * @enum_partial ContactsChangeType
 * @member StoreChanged
 * @member PermissionChanged
 * @enum_end
 */

