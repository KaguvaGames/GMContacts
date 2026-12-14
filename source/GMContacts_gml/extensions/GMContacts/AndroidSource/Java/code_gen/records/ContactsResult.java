// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;
import java.util.List;

public record ContactsResult(boolean success, int error, String message, boolean cancelled, java.util.List<Contact> contacts, int total, int offset, boolean has_more) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 10;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        ContactsResultCodec.write(b, this);
    }
}
