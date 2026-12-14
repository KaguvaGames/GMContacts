// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;
import java.util.Optional;
import java.util.List;

public record ContactsInput(java.util.Optional<String> given_name, java.util.Optional<String> middle_name, java.util.Optional<String> family_name, java.util.Optional<String> name_prefix, java.util.Optional<String> name_suffix, java.util.Optional<String> nickname, java.util.Optional<String> organization, java.util.Optional<String> job_title, java.util.Optional<java.util.List<ContactsPhone>> phones, java.util.Optional<java.util.List<ContactsEmail>> emails, java.util.Optional<java.util.List<ContactsAddress>> addresses, java.util.Optional<java.util.List<String>> urls, java.util.Optional<String> birthday, java.util.Optional<String> note) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 9;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        ContactsInputCodec.write(b, this);
    }
}
