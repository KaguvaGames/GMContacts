// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class ContactsWriteResultCodec {
    private ContactsWriteResultCodec()
    {
    }
    public static ContactsWriteResult read(ByteBuffer b)
    {
        boolean success = GMExtWire.readBool(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        String id = GMExtWire.readString(b);

        return new ContactsWriteResult(success, error, message, id);
    }

    public static void write(GMExtWire.IByteWriter b, ContactsWriteResult obj)
    {
        GMExtWire.writeBool(b, obj.success());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

        GMExtWire.writeString(b, obj.id());

    }
}