// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

public final class ContactsChangeEventCodec {
    private ContactsChangeEventCodec()
    {
    }
    public static ContactsChangeEvent read(ByteBuffer b)
    {
        ContactsChangeType type = ContactsChangeType.from(GMExtWire.readI32(b));

        int permission = GMExtWire.readI32(b);

        return new ContactsChangeEvent(type, permission);
    }

    public static void write(GMExtWire.IByteWriter b, ContactsChangeEvent obj)
    {
        GMExtWire.writeI32(b, obj.type().value());

        GMExtWire.writeI32(b, obj.permission());

    }
}