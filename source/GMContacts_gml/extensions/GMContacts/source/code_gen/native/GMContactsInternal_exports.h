// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMContacts_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMContacts_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__contacts_get_version();
GMEXPORT char* __EXT_NATIVE__contacts_last_error();
GMEXPORT double __EXT_NATIVE__contacts_shutdown();
GMEXPORT double __EXT_NATIVE__contacts_is_supported();
GMEXPORT double __EXT_NATIVE__contacts_picker_is_supported();
GMEXPORT double __EXT_NATIVE__contacts_write_is_enabled();
GMEXPORT double __EXT_NATIVE__contacts_get_permission(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__contacts_request_permission(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__contacts_manage_limited_access(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__contacts_open_settings();
GMEXPORT double __EXT_NATIVE__contacts_pick(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__contacts_query(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__contacts_get(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__contacts_get_thumbnail(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__contacts_watch(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__contacts_unwatch();
GMEXPORT double __EXT_NATIVE__contacts_image_width(double image);
GMEXPORT double __EXT_NATIVE__contacts_image_height(double image);
GMEXPORT double __EXT_NATIVE__contacts_image_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__contacts_image_free(double image);
GMEXPORT double __EXT_NATIVE__contacts_add(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__contacts_update(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__contacts_delete(char* __arg_buffer, double __arg_buffer_length);

