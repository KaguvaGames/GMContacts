// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class ContactsAddressCodec {
    private ContactsAddressCodec()
    {
    }
    public static ContactsAddress read(ByteBuffer b)
    {
        String label = GMExtWire.readString(b);

        String street = GMExtWire.readString(b);

        String city = GMExtWire.readString(b);

        String region = GMExtWire.readString(b);

        String postcode = GMExtWire.readString(b);

        String country = GMExtWire.readString(b);

        String formatted = GMExtWire.readString(b);

        return new ContactsAddress(label, street, city, region, postcode, country, formatted);
    }

    public static void write(GMExtWire.IByteWriter b, ContactsAddress obj)
    {
        GMExtWire.writeString(b, obj.label());

        GMExtWire.writeString(b, obj.street());

        GMExtWire.writeString(b, obj.city());

        GMExtWire.writeString(b, obj.region());

        GMExtWire.writeString(b, obj.postcode());

        GMExtWire.writeString(b, obj.country());

        GMExtWire.writeString(b, obj.formatted());

    }
}