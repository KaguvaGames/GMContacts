// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum ContactsAccess
{
    Read((int)0),
    ReadWrite((int)1);

    private final int value;
    private ContactsAccess(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static ContactsAccess from(int v)
    {
        switch (v)
        {
            case 0:
                return ContactsAccess.Read;
            case 1:
                return ContactsAccess.ReadWrite;
            default:
                return null;
        }
    }
}