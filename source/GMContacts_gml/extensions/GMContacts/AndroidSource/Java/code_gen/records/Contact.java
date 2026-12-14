// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;
import java.util.List;

public record Contact(String id, String display_name, String given_name, String middle_name, String family_name, String name_prefix, String name_suffix, String nickname, String organization, String job_title, java.util.List<ContactsPhone> phones, java.util.List<ContactsEmail> emails, java.util.List<ContactsAddress> addresses, java.util.List<String> urls, String birthday, String note, boolean has_thumbnail, int thumbnail) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 8;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        ContactCodec.write(b, this);
    }
}
