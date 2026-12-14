// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import ${YYAndroidPackageName}.records.*;

public final class ContactsQueryCodec {
    private ContactsQueryCodec()
    {
    }
    public static ContactsQuery read(ByteBuffer b)
    {
        java.util.Optional<String> search = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_search = GMExtWire.readString(b);
            search = java.util.Optional.of(__opt_search);
        }

        java.util.Optional<Integer> fields = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_fields = GMExtWire.readI32(b);
            fields = java.util.Optional.of(__opt_fields);
        }

        java.util.Optional<Integer> offset = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_offset = GMExtWire.readI32(b);
            offset = java.util.Optional.of(__opt_offset);
        }

        java.util.Optional<Integer> limit = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_limit = GMExtWire.readI32(b);
            limit = java.util.Optional.of(__opt_limit);
        }

        return new ContactsQuery(search, fields, offset, limit);
    }

    public static void write(GMExtWire.IByteWriter b, ContactsQuery obj)
    {
        GMExtWire.writeBool(b, obj.search() != null && obj.search().isPresent());
        if (obj.search() != null && obj.search().isPresent())
        {
            GMExtWire.writeString(b, obj.search().get());
        }

        GMExtWire.writeBool(b, obj.fields() != null && obj.fields().isPresent());
        if (obj.fields() != null && obj.fields().isPresent())
        {
            GMExtWire.writeI32(b, obj.fields().get());
        }

        GMExtWire.writeBool(b, obj.offset() != null && obj.offset().isPresent());
        if (obj.offset() != null && obj.offset().isPresent())
        {
            GMExtWire.writeI32(b, obj.offset().get());
        }

        GMExtWire.writeBool(b, obj.limit() != null && obj.limit().isPresent());
        if (obj.limit() != null && obj.limit().isPresent())
        {
            GMExtWire.writeI32(b, obj.limit().get());
        }

    }
}