// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};

import java.nio.ByteBuffer;
import java.util.*;
import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;
import ${YYAndroidPackageName}.codecs.*;
import ${YYAndroidPackageName}.enums.*;

public abstract class GMContactsInternal extends RunnerSocial implements GMContactsInterface {

    private final GMExtWire.DispatchQueue __dispatch_queue = new GMExtWire.DispatchQueue();
    public double __EXT_NATIVE__GMContacts_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __dispatch_queue.fetch(__ret_buffer);
    }

    private final Deque<ByteBuffer> __buffer_queue = new ArrayDeque<>();
    public double __EXT_NATIVE__GMContacts_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        __buffer_queue.offer(__arg_buffer);
        return 0;
    }

    public String __EXT_NATIVE__contacts_get_version()
    {
        String __result = contacts_get_version();
        return __result;
    }

    public String __EXT_NATIVE__contacts_last_error()
    {
        String __result = contacts_last_error();
        return __result;
    }

    public double __EXT_NATIVE__contacts_shutdown()
    {
        contacts_shutdown();
        return 0;
    }

    public double __EXT_NATIVE__contacts_is_supported()
    {
        boolean __result = contacts_is_supported();
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__contacts_picker_is_supported()
    {
        boolean __result = contacts_picker_is_supported();
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__contacts_write_is_enabled()
    {
        boolean __result = contacts_write_is_enabled();
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__contacts_get_permission(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: access, type: enum ContactsAccess
        ContactsAccess access = ContactsAccess.from(GMExtWire.readI32(__arg_buffer));

        int __result = contacts_get_permission(access);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_request_permission(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: access, type: enum ContactsAccess
        ContactsAccess access = ContactsAccess.from(GMExtWire.readI32(__arg_buffer));

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = contacts_request_permission(access, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_manage_limited_access(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = contacts_manage_limited_access(callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_open_settings()
    {
        int __result = contacts_open_settings();
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_pick(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: fields, type: Int32
        int fields = GMExtWire.readI32(__arg_buffer);

        // field: multiple, type: Bool
        boolean multiple = GMExtWire.readBool(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = contacts_pick(fields, multiple, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_query(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: options, type: optional<struct ContactsQuery>
        java.util.Optional<ContactsQuery> options = java.util.Optional.empty();
        if (GMExtWire.readBool(__arg_buffer))
        {
            ContactsQuery __opt_options = ContactsQueryCodec.read(__arg_buffer);
            options = java.util.Optional.of(__opt_options);
        }

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = contacts_query(options, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_get(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: id, type: String
        String id = GMExtWire.readString(__arg_buffer);

        // field: fields, type: Int32
        int fields = GMExtWire.readI32(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = contacts_get(id, fields, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_get_thumbnail(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: id, type: String
        String id = GMExtWire.readString(__arg_buffer);

        // field: full_size, type: Bool
        boolean full_size = GMExtWire.readBool(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = contacts_get_thumbnail(id, full_size, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_watch(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = contacts_watch(callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_unwatch()
    {
        int __result = contacts_unwatch();
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_image_width(double image)
    {
        int __result = contacts_image_width((int)image);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_image_height(double image)
    {
        int __result = contacts_image_height((int)image);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_image_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: image, type: Int32
        int image = GMExtWire.readI32(__arg_buffer);

        // field: buffer, type: Buffer
        java.nio.ByteBuffer buffer = __buffer_queue.poll();

        // field: offset, type: Int32
        int offset = GMExtWire.readI32(__arg_buffer);

        int __result = contacts_image_read(image, buffer, offset);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_image_free(double image)
    {
        int __result = contacts_image_free((int)image);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_add(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: contact, type: struct ContactsInput
        ContactsInput contact = ContactsInputCodec.read(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = contacts_add(contact, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_update(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: id, type: String
        String id = GMExtWire.readString(__arg_buffer);

        // field: contact, type: struct ContactsInput
        ContactsInput contact = ContactsInputCodec.read(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = contacts_update(id, contact, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__contacts_delete(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: id, type: String
        String id = GMExtWire.readString(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = contacts_delete(id, callback);
        return (double)__result;
    }

}