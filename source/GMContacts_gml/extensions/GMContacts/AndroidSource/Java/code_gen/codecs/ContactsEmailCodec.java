// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class ContactsEmailCodec {
    private ContactsEmailCodec()
    {
    }
    public static ContactsEmail read(ByteBuffer b)
    {
        String label = GMExtWire.readString(b);

        String address = GMExtWire.readString(b);

        return new ContactsEmail(label, address);
    }

    public static void write(GMExtWire.IByteWriter b, ContactsEmail obj)
    {
        GMExtWire.writeString(b, obj.label());

        GMExtWire.writeString(b, obj.address());

    }
}