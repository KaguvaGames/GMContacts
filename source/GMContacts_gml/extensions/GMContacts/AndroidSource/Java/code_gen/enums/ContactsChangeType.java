// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum ContactsChangeType
{
    StoreChanged((int)0),
    PermissionChanged((int)1);

    private final int value;
    private ContactsChangeType(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static ContactsChangeType from(int v)
    {
        switch (v)
        {
            case 0:
                return ContactsChangeType.StoreChanged;
            case 1:
                return ContactsChangeType.PermissionChanged;
            default:
                return null;
        }
    }
}