// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import java.util.List;
import ${YYAndroidPackageName}.records.*;

public final class ContactsInputCodec {
    private ContactsInputCodec()
    {
    }
    public static ContactsInput read(ByteBuffer b)
    {
        java.util.Optional<String> given_name = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_given_name = GMExtWire.readString(b);
            given_name = java.util.Optional.of(__opt_given_name);
        }

        java.util.Optional<String> middle_name = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_middle_name = GMExtWire.readString(b);
            middle_name = java.util.Optional.of(__opt_middle_name);
        }

        java.util.Optional<String> family_name = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_family_name = GMExtWire.readString(b);
            family_name = java.util.Optional.of(__opt_family_name);
        }

        java.util.Optional<String> name_prefix = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_name_prefix = GMExtWire.readString(b);
            name_prefix = java.util.Optional.of(__opt_name_prefix);
        }

        java.util.Optional<String> name_suffix = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_name_suffix = GMExtWire.readString(b);
            name_suffix = java.util.Optional.of(__opt_name_suffix);
        }

        java.util.Optional<String> nickname = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_nickname = GMExtWire.readString(b);
            nickname = java.util.Optional.of(__opt_nickname);
        }

        java.util.Optional<String> organization = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_organization = GMExtWire.readString(b);
            organization = java.util.Optional.of(__opt_organization);
        }

        java.util.Optional<String> job_title = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_job_title = GMExtWire.readString(b);
            job_title = java.util.Optional.of(__opt_job_title);
        }

        java.util.Optional<java.util.List<ContactsPhone>> phones = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            java.util.List<ContactsPhone> __opt_phones = GMExtWire.readList(b, bb -> ContactsPhoneCodec.read(bb));
            phones = java.util.Optional.of(__opt_phones);
        }

        java.util.Optional<java.util.List<ContactsEmail>> emails = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            java.util.List<ContactsEmail> __opt_emails = GMExtWire.readList(b, bb -> ContactsEmailCodec.read(bb));
            emails = java.util.Optional.of(__opt_emails);
        }

        java.util.Optional<java.util.List<ContactsAddress>> addresses = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            java.util.List<ContactsAddress> __opt_addresses = GMExtWire.readList(b, bb -> ContactsAddressCodec.read(bb));
            addresses = java.util.Optional.of(__opt_addresses);
        }

        java.util.Optional<java.util.List<String>> urls = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            java.util.List<String> __opt_urls = GMExtWire.readList(b, bb -> GMExtWire.readString(bb));
            urls = java.util.Optional.of(__opt_urls);
        }

        java.util.Optional<String> birthday = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_birthday = GMExtWire.readString(b);
            birthday = java.util.Optional.of(__opt_birthday);
        }

        java.util.Optional<String> note = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_note = GMExtWire.readString(b);
            note = java.util.Optional.of(__opt_note);
        }

        return new ContactsInput(given_name, middle_name, family_name, name_prefix, name_suffix, nickname, organization, job_title, phones, emails, addresses, urls, birthday, note);
    }

    public static void write(GMExtWire.IByteWriter b, ContactsInput obj)
    {
        GMExtWire.writeBool(b, obj.given_name() != null && obj.given_name().isPresent());
        if (obj.given_name() != null && obj.given_name().isPresent())
        {
            GMExtWire.writeString(b, obj.given_name().get());
        }

        GMExtWire.writeBool(b, obj.middle_name() != null && obj.middle_name().isPresent());
        if (obj.middle_name() != null && obj.middle_name().isPresent())
        {
            GMExtWire.writeString(b, obj.middle_name().get());
        }

        GMExtWire.writeBool(b, obj.family_name() != null && obj.family_name().isPresent());
        if (obj.family_name() != null && obj.family_name().isPresent())
        {
            GMExtWire.writeString(b, obj.family_name().get());
        }

        GMExtWire.writeBool(b, obj.name_prefix() != null && obj.name_prefix().isPresent());
        if (obj.name_prefix() != null && obj.name_prefix().isPresent())
        {
            GMExtWire.writeString(b, obj.name_prefix().get());
        }

        GMExtWire.writeBool(b, obj.name_suffix() != null && obj.name_suffix().isPresent());
        if (obj.name_suffix() != null && obj.name_suffix().isPresent())
        {
            GMExtWire.writeString(b, obj.name_suffix().get());
        }

        GMExtWire.writeBool(b, obj.nickname() != null && obj.nickname().isPresent());
        if (obj.nickname() != null && obj.nickname().isPresent())
        {
            GMExtWire.writeString(b, obj.nickname().get());
        }

        GMExtWire.writeBool(b, obj.organization() != null && obj.organization().isPresent());
        if (obj.organization() != null && obj.organization().isPresent())
        {
            GMExtWire.writeString(b, obj.organization().get());
        }

        GMExtWire.writeBool(b, obj.job_title() != null && obj.job_title().isPresent());
        if (obj.job_title() != null && obj.job_title().isPresent())
        {
            GMExtWire.writeString(b, obj.job_title().get());
        }

        GMExtWire.writeBool(b, obj.phones() != null && obj.phones().isPresent());
        if (obj.phones() != null && obj.phones().isPresent())
        {
            GMExtWire.writeList(b, obj.phones().get(), (bb, x) -> ContactsPhoneCodec.write(bb, x));
        }

        GMExtWire.writeBool(b, obj.emails() != null && obj.emails().isPresent());
        if (obj.emails() != null && obj.emails().isPresent())
        {
            GMExtWire.writeList(b, obj.emails().get(), (bb, x) -> ContactsEmailCodec.write(bb, x));
        }

        GMExtWire.writeBool(b, obj.addresses() != null && obj.addresses().isPresent());
        if (obj.addresses() != null && obj.addresses().isPresent())
        {
            GMExtWire.writeList(b, obj.addresses().get(), (bb, x) -> ContactsAddressCodec.write(bb, x));
        }

        GMExtWire.writeBool(b, obj.urls() != null && obj.urls().isPresent());
        if (obj.urls() != null && obj.urls().isPresent())
        {
            GMExtWire.writeList(b, obj.urls().get(), (bb, x) -> GMExtWire.writeString(bb, x));
        }

        GMExtWire.writeBool(b, obj.birthday() != null && obj.birthday().isPresent());
        if (obj.birthday() != null && obj.birthday().isPresent())
        {
            GMExtWire.writeString(b, obj.birthday().get());
        }

        GMExtWire.writeBool(b, obj.note() != null && obj.note().isPresent());
        if (obj.note() != null && obj.note().isPresent())
        {
            GMExtWire.writeString(b, obj.note().get());
        }

    }
}