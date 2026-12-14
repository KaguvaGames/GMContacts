// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum ContactsField
{
    Names((int)1),
    Phones((int)2),
    Emails((int)4),
    Addresses((int)8),
    Organization((int)16),
    Birthday((int)32),
    Note((int)64),
    Urls((int)128),
    Thumbnail((int)256),
    Default((int)7),
    All((int)511);

    private final int value;
    private ContactsField(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static ContactsField from(int v)
    {
        switch (v)
        {
            case 1:
                return ContactsField.Names;
            case 2:
                return ContactsField.Phones;
            case 4:
                return ContactsField.Emails;
            case 8:
                return ContactsField.Addresses;
            case 16:
                return ContactsField.Organization;
            case 32:
                return ContactsField.Birthday;
            case 64:
                return ContactsField.Note;
            case 128:
                return ContactsField.Urls;
            case 256:
                return ContactsField.Thumbnail;
            case 7:
                return ContactsField.Default;
            case 511:
                return ContactsField.All;
            default:
                return null;
        }
    }
}