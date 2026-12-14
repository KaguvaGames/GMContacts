// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

import java.util.Optional;
import java.util.List;

public interface GMContactsInterface {
    public String contacts_get_version();
    public String contacts_last_error();
    public void contacts_shutdown();
    public boolean contacts_is_supported();
    public boolean contacts_picker_is_supported();
    public boolean contacts_write_is_enabled();
    public int contacts_get_permission(ContactsAccess access);
    public int contacts_request_permission(ContactsAccess access, GMFunction callback);
    public int contacts_manage_limited_access(GMFunction callback);
    public int contacts_open_settings();
    public int contacts_pick(int fields, boolean multiple, GMFunction callback);
    public int contacts_query(java.util.Optional<ContactsQuery> options, GMFunction callback);
    public int contacts_get(String id, int fields, GMFunction callback);
    public int contacts_get_thumbnail(String id, boolean full_size, GMFunction callback);
    public int contacts_watch(GMFunction callback);
    public int contacts_unwatch();
    public int contacts_image_width(int image);
    public int contacts_image_height(int image);
    public int contacts_image_read(int image, java.nio.ByteBuffer buffer, int offset);
    public int contacts_image_free(int image);
    public int contacts_add(ContactsInput contact, GMFunction callback);
    public int contacts_update(String id, ContactsInput contact, GMFunction callback);
    public int contacts_delete(String id, GMFunction callback);
}