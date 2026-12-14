// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class ContactsPermissionResultCodec {
    private ContactsPermissionResultCodec()
    {
    }
    public static ContactsPermissionResult read(ByteBuffer b)
    {
        boolean success = GMExtWire.readBool(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        int permission = GMExtWire.readI32(b);

        return new ContactsPermissionResult(success, error, message, permission);
    }

    public static void write(GMExtWire.IByteWriter b, ContactsPermissionResult obj)
    {
        GMExtWire.writeBool(b, obj.success());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

        GMExtWire.writeI32(b, obj.permission());

    }
}