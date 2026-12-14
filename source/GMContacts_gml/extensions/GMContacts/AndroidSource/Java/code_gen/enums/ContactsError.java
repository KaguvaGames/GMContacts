// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum ContactsError
{
    Ok((int)0),
    Unsupported((int)-1),
    PermissionDenied((int)-2),
    Busy((int)-3),
    NotFound((int)-4),
    InvalidArgument((int)-5),
    Cancelled((int)-6),
    NoActivity((int)-7),
    Failed((int)-8),
    WriteDisabled((int)-9),
    InvalidHandle((int)-10),
    MissingUsageDescription((int)-11);

    private final int value;
    private ContactsError(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static ContactsError from(int v)
    {
        switch (v)
        {
            case 0:
                return ContactsError.Ok;
            case -1:
                return ContactsError.Unsupported;
            case -2:
                return ContactsError.PermissionDenied;
            case -3:
                return ContactsError.Busy;
            case -4:
                return ContactsError.NotFound;
            case -5:
                return ContactsError.InvalidArgument;
            case -6:
                return ContactsError.Cancelled;
            case -7:
                return ContactsError.NoActivity;
            case -8:
                return ContactsError.Failed;
            case -9:
                return ContactsError.WriteDisabled;
            case -10:
                return ContactsError.InvalidHandle;
            case -11:
                return ContactsError.MissingUsageDescription;
            default:
                return null;
        }
    }
}