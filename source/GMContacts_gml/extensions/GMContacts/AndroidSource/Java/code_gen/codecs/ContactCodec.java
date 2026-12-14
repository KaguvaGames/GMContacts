// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.List;
import ${YYAndroidPackageName}.records.*;

public final class ContactCodec {
    private ContactCodec()
    {
    }
    public static Contact read(ByteBuffer b)
    {
        String id = GMExtWire.readString(b);

        String display_name = GMExtWire.readString(b);

        String given_name = GMExtWire.readString(b);

        String middle_name = GMExtWire.readString(b);

        String family_name = GMExtWire.readString(b);

        String name_prefix = GMExtWire.readString(b);

        String name_suffix = GMExtWire.readString(b);

        String nickname = GMExtWire.readString(b);

        String organization = GMExtWire.readString(b);

        String job_title = GMExtWire.readString(b);

        java.util.List<ContactsPhone> phones = GMExtWire.readList(b, bb -> ContactsPhoneCodec.read(bb));

        java.util.List<ContactsEmail> emails = GMExtWire.readList(b, bb -> ContactsEmailCodec.read(bb));

        java.util.List<ContactsAddress> addresses = GMExtWire.readList(b, bb -> ContactsAddressCodec.read(bb));

        java.util.List<String> urls = GMExtWire.readList(b, bb -> GMExtWire.readString(bb));

        String birthday = GMExtWire.readString(b);

        String note = GMExtWire.readString(b);

        boolean has_thumbnail = GMExtWire.readBool(b);

        int thumbnail = GMExtWire.readI32(b);

        return new Contact(id, display_name, given_name, middle_name, family_name, name_prefix, name_suffix, nickname, organization, job_title, phones, emails, addresses, urls, birthday, note, has_thumbnail, thumbnail);
    }

    public static void write(GMExtWire.IByteWriter b, Contact obj)
    {
        GMExtWire.writeString(b, obj.id());

        GMExtWire.writeString(b, obj.display_name());

        GMExtWire.writeString(b, obj.given_name());

        GMExtWire.writeString(b, obj.middle_name());

        GMExtWire.writeString(b, obj.family_name());

        GMExtWire.writeString(b, obj.name_prefix());

        GMExtWire.writeString(b, obj.name_suffix());

        GMExtWire.writeString(b, obj.nickname());

        GMExtWire.writeString(b, obj.organization());

        GMExtWire.writeString(b, obj.job_title());

        GMExtWire.writeList(b, obj.phones(), (bb, x) -> ContactsPhoneCodec.write(bb, x));

        GMExtWire.writeList(b, obj.emails(), (bb, x) -> ContactsEmailCodec.write(bb, x));

        GMExtWire.writeList(b, obj.addresses(), (bb, x) -> ContactsAddressCodec.write(bb, x));

        GMExtWire.writeList(b, obj.urls(), (bb, x) -> GMExtWire.writeString(bb, x));

        GMExtWire.writeString(b, obj.birthday());

        GMExtWire.writeString(b, obj.note());

        GMExtWire.writeBool(b, obj.has_thumbnail());

        GMExtWire.writeI32(b, obj.thumbnail());

    }
}