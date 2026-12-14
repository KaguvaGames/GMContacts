// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.List;
import ${YYAndroidPackageName}.records.*;

public final class ContactsResultCodec {
    private ContactsResultCodec()
    {
    }
    public static ContactsResult read(ByteBuffer b)
    {
        boolean success = GMExtWire.readBool(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        boolean cancelled = GMExtWire.readBool(b);

        java.util.List<Contact> contacts = GMExtWire.readList(b, bb -> ContactCodec.read(bb));

        int total = GMExtWire.readI32(b);

        int offset = GMExtWire.readI32(b);

        boolean has_more = GMExtWire.readBool(b);

        return new ContactsResult(success, error, message, cancelled, contacts, total, offset, has_more);
    }

    public static void write(GMExtWire.IByteWriter b, ContactsResult obj)
    {
        GMExtWire.writeBool(b, obj.success());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

        GMExtWire.writeBool(b, obj.cancelled());

        GMExtWire.writeList(b, obj.contacts(), (bb, x) -> ContactCodec.write(bb, x));

        GMExtWire.writeI32(b, obj.total());

        GMExtWire.writeI32(b, obj.offset());

        GMExtWire.writeBool(b, obj.has_more());

    }
}