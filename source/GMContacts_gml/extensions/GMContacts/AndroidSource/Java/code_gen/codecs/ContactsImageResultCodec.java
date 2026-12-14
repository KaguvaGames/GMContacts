// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class ContactsImageResultCodec {
    private ContactsImageResultCodec()
    {
    }
    public static ContactsImageResult read(ByteBuffer b)
    {
        boolean success = GMExtWire.readBool(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        int image = GMExtWire.readI32(b);

        int width = GMExtWire.readI32(b);

        int height = GMExtWire.readI32(b);

        return new ContactsImageResult(success, error, message, image, width, height);
    }

    public static void write(GMExtWire.IByteWriter b, ContactsImageResult obj)
    {
        GMExtWire.writeBool(b, obj.success());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

        GMExtWire.writeI32(b, obj.image());

        GMExtWire.writeI32(b, obj.width());

        GMExtWire.writeI32(b, obj.height());

    }
}