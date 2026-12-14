// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum ContactsPermission
{
    Unsupported((int)-1),
    NotDetermined((int)0),
    Denied((int)1),
    Restricted((int)2),
    Limited((int)3),
    Full((int)4);

    private final int value;
    private ContactsPermission(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static ContactsPermission from(int v)
    {
        switch (v)
        {
            case -1:
                return ContactsPermission.Unsupported;
            case 0:
                return ContactsPermission.NotDetermined;
            case 1:
                return ContactsPermission.Denied;
            case 2:
                return ContactsPermission.Restricted;
            case 3:
                return ContactsPermission.Limited;
            case 4:
                return ContactsPermission.Full;
            default:
                return null;
        }
    }
}