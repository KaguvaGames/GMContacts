// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class ContactsPhoneCodec {
    private ContactsPhoneCodec()
    {
    }
    public static ContactsPhone read(ByteBuffer b)
    {
        String label = GMExtWire.readString(b);

        String number = GMExtWire.readString(b);

        return new ContactsPhone(label, number);
    }

    public static void write(GMExtWire.IByteWriter b, ContactsPhone obj)
    {
        GMExtWire.writeString(b, obj.label());

        GMExtWire.writeString(b, obj.number());

    }
}