package ${YYAndroidPackageName};

import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

import android.Manifest;
import android.app.Activity;
import android.content.ContentProviderOperation;
import android.content.ContentProviderResult;
import android.content.ContentResolver;
import android.content.ContentUris;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.database.ContentObserver;
import android.database.Cursor;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.net.Uri;
import android.os.Handler;
import android.os.Looper;
import android.provider.ContactsContract;
import android.provider.ContactsContract.CommonDataKinds;
import android.provider.Settings;
import android.util.Log;

import java.io.InputStream;
import java.nio.ByteBuffer;
import java.text.Collator;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * GMContacts for Android: ContactsContract.
 *
 * Threads: every contacts_* entry point runs on the runner thread. Dialogs and activities start on the UI thread
 * (runOnUiThread); their answers come back on the UI thread through RunnerSocial's onRequestPermissionsResult /
 * onActivityResult. Reading and writing the provider runs on one background thread (ioExecutor), so the game never
 * waits for the database. Callbacks go through GMFunction.call, which is thread-safe and delivers on the next frame.
 *
 * Contact ids are "<lookup key>/<contact _ID>": Contacts.lookupContact finds the contact again even after the
 * provider re-aggregated it (the _ID alone can change after a sync).
 *
 * Privacy: nothing here logs or stores contact data. Logs carry counts and error texts only.
 */
public class GMContacts extends GMContactsInternal {

    private static final String LOG_TAG = "GMContacts";
    private static final String VERSION = "GMContacts 1.0.0 (android)";

    // ContactsError
    private static final int OK = 0;
    private static final int UNSUPPORTED = -1;
    private static final int PERMISSION_DENIED = -2;
    private static final int BUSY = -3;
    private static final int NOT_FOUND = -4;
    private static final int INVALID_ARGUMENT = -5;
    private static final int CANCELLED = -6;
    private static final int NO_ACTIVITY = -7;
    private static final int FAILED = -8;
    private static final int WRITE_DISABLED = -9;
    private static final int INVALID_HANDLE = -10;

    // ContactsPermission
    private static final int PERM_NOT_DETERMINED = 0;
    private static final int PERM_DENIED = 1;
    private static final int PERM_FULL = 4;

    // ContactsField
    private static final int F_NAMES = 1, F_PHONES = 2, F_EMAILS = 4, F_ADDRESSES = 8, F_ORGANIZATION = 16,
            F_BIRTHDAY = 32, F_NOTE = 64, F_URLS = 128, F_THUMBNAIL = 256, F_DEFAULT = 7, F_ALL = 511;

    private static final int REQUEST_PERMISSION = 0x4743;   // "GC"
    private static final int REQUEST_PICK = 0x4744;
    private static final int MAX_LIMIT = 500;
    private static final int MAX_IMAGES = 1024;
    private static final int MAX_FULL_PHOTO_SIDE = 1024;
    private static final String PREFS = "gmcontacts";

    // ---------------------------------------------------------------------------------------------------------------
    // State
    // ---------------------------------------------------------------------------------------------------------------

    private final ExecutorService ioExecutor = Executors.newSingleThreadExecutor(r -> {
        Thread t = new Thread(r, "GMContacts-io");
        t.setDaemon(true);
        return t;
    });

    private final Object stateLock = new Object();
    private GMFunction pendingPermission = null;       // guarded by stateLock
    private boolean pendingPermissionWrite = false;    // guarded by stateLock
    private GMFunction pendingPick = null;             // guarded by stateLock
    private int pendingPickFields = 0;                 // guarded by stateLock
    private GMFunction watchCallback = null;           // guarded by stateLock
    private ContentObserver observer = null;           // guarded by stateLock
    private int lastSeenPermission = -100;             // guarded by stateLock

    private static final class Image {
        final int width, height;
        final byte[] rgba;
        Image(int w, int h, byte[] p) { width = w; height = h; rgba = p; }
    }
    private final Map<Integer, Image> images = new ConcurrentHashMap<>();
    private final AtomicInteger nextImage = new AtomicInteger(1);

    private final Object errorLock = new Object();
    private String lastError = "";

    private final Handler mainHandler = new Handler(Looper.getMainLooper());

    // ---------------------------------------------------------------------------------------------------------------
    // Helpers
    // ---------------------------------------------------------------------------------------------------------------

    private int fail(int error, String message) {
        synchronized (errorLock) { lastError = message; }
        Log.w(LOG_TAG, message);
        return error;
    }

    private static Activity activity() {
        return RunnerActivity.CurrentActivity;
    }

    private static Context context() {
        Activity a = RunnerActivity.CurrentActivity;
        return a != null ? a.getApplicationContext() : null;
    }

    private static boolean declares(Context ctx, String permission) {
        try {
            PackageInfo info = ctx.getPackageManager().getPackageInfo(ctx.getPackageName(), PackageManager.GET_PERMISSIONS);
            if (info.requestedPermissions == null) return false;
            for (String p : info.requestedPermissions) if (permission.equals(p)) return true;
        } catch (Exception e) {
            Log.w(LOG_TAG, "getPackageInfo failed: " + e.getMessage());
        }
        return false;
    }

    private static boolean granted(Context ctx, String permission) {
        return ctx.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED;
    }

    private static String nz(String s) { return s != null ? s : ""; }

    private static void callOnce(GMFunction cb, Object payload) {
        if (cb == null) return;
        cb.call(payload);
        cb.release();
    }

    private static ContactsResult resultError(int error, String message) {
        return new ContactsResult(false, error, message, error == CANCELLED, new ArrayList<>(), 0, 0, false);
    }

    private static ContactsWriteResult writeError(int error, String message, String id) {
        return new ContactsWriteResult(false, error, message, nz(id));
    }

    private static ContactsImageResult imageError(int error, String message) {
        return new ContactsImageResult(false, error, message, 0, 0, 0);
    }

    /** ContactsPermission for READ (write = false) or READ + WRITE (write = true). */
    private int permissionFor(Context ctx, boolean write) {
        if (ctx == null) return PERM_NOT_DETERMINED;
        String[] perms = write
                ? new String[] { Manifest.permission.READ_CONTACTS, Manifest.permission.WRITE_CONTACTS }
                : new String[] { Manifest.permission.READ_CONTACTS };
        boolean all = true;
        for (String p : perms) {
            if (!declares(ctx, p)) return PERM_DENIED;   // not in the manifest: can never be granted
            if (!granted(ctx, p)) all = false;
        }
        if (all) return PERM_FULL;
        SharedPreferences prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        boolean asked = prefs.getBoolean(write ? "asked_write" : "asked_read", false);
        return asked ? PERM_DENIED : PERM_NOT_DETERMINED;
    }

    private boolean canRead(Context ctx) {
        return ctx != null && granted(ctx, Manifest.permission.READ_CONTACTS);
    }

    private int writeCheck(Context ctx) {
        if (ctx == null) return fail(NO_ACTIVITY, "The game's activity is not available yet");
        if (!declares(ctx, Manifest.permission.WRITE_CONTACTS))
            return fail(WRITE_DISABLED, "Writing is off: turn on the GMContacts option \"Enable writing\" (WRITE_CONTACTS)");
        if (!granted(ctx, Manifest.permission.WRITE_CONTACTS) || !granted(ctx, Manifest.permission.READ_CONTACTS))
            return fail(PERMISSION_DENIED, "No contacts write permission: call contacts_request_permission(ContactsAccess.ReadWrite)");
        return OK;
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Library
    // ---------------------------------------------------------------------------------------------------------------

    @Override
    public String contacts_get_version() {
        return VERSION;
    }

    @Override
    public String contacts_last_error() {
        synchronized (errorLock) { return lastError; }
    }

    @Override
    public void contacts_shutdown() {
        GMFunction perm, pick, watch;
        ContentObserver obs;
        synchronized (stateLock) {
            perm = pendingPermission; pendingPermission = null;
            pick = pendingPick; pendingPick = null;
            watch = watchCallback; watchCallback = null;
            obs = observer; observer = null;
        }
        if (perm != null) perm.release();
        if (pick != null) pick.release();
        if (watch != null) watch.release();
        unregister(obs);
        images.clear();
    }

    @Override
    public void onDestroy() {
        contacts_shutdown();
    }

    @Override
    public boolean contacts_is_supported() {
        return true;
    }

    @Override
    public boolean contacts_picker_is_supported() {
        Context ctx = context();
        if (ctx == null) return false;
        Intent i = new Intent(Intent.ACTION_PICK, ContactsContract.Contacts.CONTENT_URI);
        return i.resolveActivity(ctx.getPackageManager()) != null;
    }

    @Override
    public boolean contacts_write_is_enabled() {
        Context ctx = context();
        return ctx != null && declares(ctx, Manifest.permission.WRITE_CONTACTS);
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Permission
    // ---------------------------------------------------------------------------------------------------------------

    @Override
    public int contacts_get_permission(ContactsAccess access) {
        return permissionFor(context(), access == ContactsAccess.ReadWrite);
    }

    private static ContactsPermissionResult permResult(int error, String message, int permission) {
        return new ContactsPermissionResult(error == OK, error, message, permission);
    }

    @Override
    public int contacts_request_permission(ContactsAccess access, GMFunction callback) {
        final boolean write = access == ContactsAccess.ReadWrite;
        final Activity act = activity();
        if (act == null) {
            int e = fail(NO_ACTIVITY, "The game's activity is not available yet");
            callOnce(callback, permResult(e, contacts_last_error(), PERM_NOT_DETERMINED));
            return e;
        }
        Context ctx = act.getApplicationContext();
        if (!declares(ctx, Manifest.permission.READ_CONTACTS)) {
            int e = fail(PERMISSION_DENIED, "READ_CONTACTS is not in the manifest: turn on the GMContacts option \"Declare READ_CONTACTS\"");
            callOnce(callback, permResult(e, contacts_last_error(), PERM_DENIED));
            return e;
        }
        if (write && !declares(ctx, Manifest.permission.WRITE_CONTACTS)) {
            int e = fail(WRITE_DISABLED, "Writing is off: turn on the GMContacts option \"Enable writing\" (WRITE_CONTACTS)");
            callOnce(callback, permResult(e, contacts_last_error(), permissionFor(ctx, true)));
            return e;
        }
        int now = permissionFor(ctx, write);
        if (now == PERM_FULL) {
            callOnce(callback, permResult(OK, "", now));
            return OK;
        }
        synchronized (stateLock) {
            if (pendingPermission != null) {
                int e = fail(BUSY, "A permission request is already open");
                callOnce(callback, permResult(e, contacts_last_error(), now));
                return e;
            }
            pendingPermission = callback;
            pendingPermissionWrite = write;
        }
        final String[] perms = write
                ? new String[] { Manifest.permission.READ_CONTACTS, Manifest.permission.WRITE_CONTACTS }
                : new String[] { Manifest.permission.READ_CONTACTS };
        act.runOnUiThread(() -> {
            try {
                act.requestPermissions(perms, REQUEST_PERMISSION);
            } catch (Exception ex) {
                GMFunction cb;
                synchronized (stateLock) { cb = pendingPermission; pendingPermission = null; }
                int e = fail(FAILED, "requestPermissions failed: " + ex.getMessage());
                callOnce(cb, permResult(e, contacts_last_error(), permissionFor(act, write)));
            }
        });
        return OK;
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        if (requestCode != REQUEST_PERMISSION) return;
        GMFunction cb;
        boolean write;
        synchronized (stateLock) {
            cb = pendingPermission; pendingPermission = null;
            write = pendingPermissionWrite;
        }
        Context ctx = context();
        // An empty result means the request was interrupted (Android's documented "cancelled" case)
        if (grantResults == null || grantResults.length == 0) {
            int e = fail(CANCELLED, "The permission request was interrupted");
            callOnce(cb, permResult(e, contacts_last_error(), permissionFor(ctx, write)));
            return;
        }
        if (ctx != null) {
            SharedPreferences.Editor ed = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit();
            ed.putBoolean("asked_read", true);
            if (write) ed.putBoolean("asked_write", true);
            ed.apply();
        }
        int perm = permissionFor(ctx, write);
        if (granted(ctx, Manifest.permission.READ_CONTACTS)) ensureObserver();
        synchronized (stateLock) { lastSeenPermission = permissionFor(ctx, false); }
        callOnce(cb, permResult(OK, "", perm));
    }

    @Override
    public int contacts_manage_limited_access(GMFunction callback) {
        int e = fail(UNSUPPORTED, "Limited contacts access is an iOS 18 feature");
        callOnce(callback, permResult(e, contacts_last_error(), permissionFor(context(), false)));
        return e;
    }

    @Override
    public int contacts_open_settings() {
        final Activity act = activity();
        if (act == null) return fail(NO_ACTIVITY, "The game's activity is not available yet");
        act.runOnUiThread(() -> {
            try {
                Intent i = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", act.getPackageName(), null));
                i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                act.startActivity(i);
            } catch (Exception ex) {
                fail(FAILED, "Could not open the settings: " + ex.getMessage());
            }
        });
        return OK;
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Picker
    // ---------------------------------------------------------------------------------------------------------------

    @Override
    public int contacts_pick(int fields, boolean multiple, GMFunction callback) {
        if ((fields & ~F_ALL) != 0) {
            int e = fail(INVALID_ARGUMENT, "contacts_pick: fields must be ContactsField flags");
            callOnce(callback, resultError(e, contacts_last_error()));
            return e;
        }
        final Activity act = activity();
        if (act == null) {
            int e = fail(NO_ACTIVITY, "The game's activity is not available yet");
            callOnce(callback, resultError(e, contacts_last_error()));
            return e;
        }
        final Intent intent = new Intent(Intent.ACTION_PICK, ContactsContract.Contacts.CONTENT_URI);
        if (intent.resolveActivity(act.getPackageManager()) == null) {
            int e = fail(UNSUPPORTED, "This device has no contact picker");
            callOnce(callback, resultError(e, contacts_last_error()));
            return e;
        }
        synchronized (stateLock) {
            if (pendingPick != null) {
                int e = fail(BUSY, "A contact picker is already open");
                callOnce(callback, resultError(e, contacts_last_error()));
                return e;
            }
            pendingPick = callback;
            pendingPickFields = fields;
        }
        act.runOnUiThread(() -> {
            try {
                act.startActivityForResult(intent, REQUEST_PICK);
            } catch (Exception ex) {
                GMFunction cb;
                synchronized (stateLock) { cb = pendingPick; pendingPick = null; }
                int e = fail(FAILED, "Could not open the contact picker: " + ex.getMessage());
                callOnce(cb, resultError(e, contacts_last_error()));
            }
        });
        return OK;
    }

    @Override
    public void onActivityResult(int requestCode, int resultCode, Intent data) {
        if (requestCode != REQUEST_PICK) return;
        final GMFunction cb;
        final int fields;
        synchronized (stateLock) {
            cb = pendingPick; pendingPick = null;
            fields = pendingPickFields;
        }
        if (cb == null) return;
        if (resultCode != Activity.RESULT_OK || data == null || data.getData() == null) {
            int e = fail(CANCELLED, "The user closed the contact picker");
            callOnce(cb, resultError(e, contacts_last_error()));
            return;
        }
        final Uri uri = data.getData();
        ioExecutor.execute(() -> {
            try {
                Context ctx = context();
                if (ctx == null) throw new IllegalStateException("no activity");
                Contact c = readPicked(ctx, uri, fields);
                if (c == null) {
                    int e = fail(NOT_FOUND, "The picked contact could not be read");
                    callOnce(cb, resultError(e, contacts_last_error()));
                    return;
                }
                List<Contact> list = new ArrayList<>();
                list.add(c);
                callOnce(cb, new ContactsResult(true, OK, "", false, list, 1, 0, false));
            } catch (Exception ex) {
                int e = fail(FAILED, "Reading the picked contact failed: " + ex.getMessage());
                callOnce(cb, resultError(e, contacts_last_error()));
            }
        });
    }

    /** The picked contact: everything asked for when READ_CONTACTS is granted, else what the picker's grant allows. */
    private Contact readPicked(Context ctx, Uri uri, int fields) {
        ContentResolver cr = ctx.getContentResolver();
        Row row;
        try (Cursor c = cr.query(uri, CONTACT_PROJECTION, null, null, null)) {
            if (c == null || !c.moveToFirst()) return null;
            row = rowOf(c);
        }
        if (canRead(ctx)) {
            Map<Long, Builder> built = loadData(cr, Collections.singletonList(row), fields);
            return built.get(row.id).build(ctx, fields);
        }
        // No READ_CONTACTS: the picker granted this one contact's URI. Its entity rows are readable on most
        // devices; when they are not, return the name (and photo) only.
        Builder b = new Builder(row);
        try (Cursor c = cr.query(Uri.withAppendedPath(uri, ContactsContract.Contacts.Entity.CONTENT_DIRECTORY),
                null, null, null, null)) {
            if (c != null) {
                while (c.moveToNext()) b.addDataRow(c, fields);
            }
        } catch (Exception ex) {
            Log.i(LOG_TAG, "Picked contact: data rows not readable without READ_CONTACTS (" + ex.getClass().getSimpleName() + ")");
        }
        return b.build(ctx, fields);
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Query
    // ---------------------------------------------------------------------------------------------------------------

    private static final class Row {
        final long id; final String lookup, name, thumbUri;
        Row(long id, String lookup, String name, String thumbUri) {
            this.id = id; this.lookup = lookup; this.name = name; this.thumbUri = thumbUri;
        }
    }

    /** Collects one contact's data rows (from every raw contact) and turns them into a Contact. */
    private final class Builder {
        final Row row;
        String given = "", middle = "", family = "", prefix = "", suffix = "", nickname = "", org = "", title = "",
                birthday = "", note = "";
        boolean nameSeen = false, orgSeen = false;
        final LinkedHashMap<String, ContactsPhone> phones = new LinkedHashMap<>();
        final LinkedHashMap<String, ContactsEmail> emails = new LinkedHashMap<>();
        final LinkedHashMap<String, ContactsAddress> addresses = new LinkedHashMap<>();
        final LinkedHashSet<String> urls = new LinkedHashSet<>();

        Builder(Row row) { this.row = row; }

        void addDataRow(Cursor c, int fields) {
            int mi = c.getColumnIndex(ContactsContract.Data.MIMETYPE);
            if (mi < 0) return;
            String mime = c.getString(mi);
            if (mime == null) return;
            switch (mime) {
                case CommonDataKinds.StructuredName.CONTENT_ITEM_TYPE:
                    if ((fields & F_NAMES) == 0 || nameSeen) break;
                    nameSeen = true;
                    given = str(c, CommonDataKinds.StructuredName.GIVEN_NAME);
                    middle = str(c, CommonDataKinds.StructuredName.MIDDLE_NAME);
                    family = str(c, CommonDataKinds.StructuredName.FAMILY_NAME);
                    prefix = str(c, CommonDataKinds.StructuredName.PREFIX);
                    suffix = str(c, CommonDataKinds.StructuredName.SUFFIX);
                    break;
                case CommonDataKinds.Nickname.CONTENT_ITEM_TYPE:
                    if ((fields & F_NAMES) != 0 && nickname.isEmpty()) nickname = str(c, CommonDataKinds.Nickname.NAME);
                    break;
                case CommonDataKinds.Phone.CONTENT_ITEM_TYPE: {
                    if ((fields & F_PHONES) == 0) break;
                    String number = str(c, CommonDataKinds.Phone.NUMBER);
                    if (number.isEmpty()) break;
                    String key = number.replaceAll("[^0-9+*#]", "");
                    if (!phones.containsKey(key))
                        phones.put(key, new ContactsPhone(phoneLabel(intv(c, CommonDataKinds.Phone.TYPE),
                                str(c, CommonDataKinds.Phone.LABEL)), number));
                    break;
                }
                case CommonDataKinds.Email.CONTENT_ITEM_TYPE: {
                    if ((fields & F_EMAILS) == 0) break;
                    String address = str(c, CommonDataKinds.Email.ADDRESS);
                    if (address.isEmpty()) break;
                    String key = address.toLowerCase();
                    if (!emails.containsKey(key))
                        emails.put(key, new ContactsEmail(emailLabel(intv(c, CommonDataKinds.Email.TYPE),
                                str(c, CommonDataKinds.Email.LABEL)), address));
                    break;
                }
                case CommonDataKinds.StructuredPostal.CONTENT_ITEM_TYPE: {
                    if ((fields & F_ADDRESSES) == 0) break;
                    String formatted = str(c, CommonDataKinds.StructuredPostal.FORMATTED_ADDRESS);
                    String street = str(c, CommonDataKinds.StructuredPostal.STREET);
                    String city = str(c, CommonDataKinds.StructuredPostal.CITY);
                    ContactsAddress a = new ContactsAddress(
                            postalLabel(intv(c, CommonDataKinds.StructuredPostal.TYPE), str(c, CommonDataKinds.StructuredPostal.LABEL)),
                            street, city, str(c, CommonDataKinds.StructuredPostal.REGION),
                            str(c, CommonDataKinds.StructuredPostal.POSTCODE),
                            str(c, CommonDataKinds.StructuredPostal.COUNTRY), formatted);
                    addresses.putIfAbsent(formatted + "|" + street + "|" + city, a);
                    break;
                }
                case CommonDataKinds.Organization.CONTENT_ITEM_TYPE:
                    if ((fields & F_ORGANIZATION) == 0 || orgSeen) break;
                    orgSeen = true;
                    org = str(c, CommonDataKinds.Organization.COMPANY);
                    title = str(c, CommonDataKinds.Organization.TITLE);
                    break;
                case CommonDataKinds.Event.CONTENT_ITEM_TYPE:
                    if ((fields & F_BIRTHDAY) == 0 || !birthday.isEmpty()) break;
                    if (intv(c, CommonDataKinds.Event.TYPE) == CommonDataKinds.Event.TYPE_BIRTHDAY)
                        birthday = normalizeBirthday(str(c, CommonDataKinds.Event.START_DATE));
                    break;
                case CommonDataKinds.Note.CONTENT_ITEM_TYPE:
                    if ((fields & F_NOTE) != 0 && note.isEmpty()) note = str(c, CommonDataKinds.Note.NOTE);
                    break;
                case CommonDataKinds.Website.CONTENT_ITEM_TYPE: {
                    if ((fields & F_URLS) == 0) break;
                    String url = str(c, CommonDataKinds.Website.URL);
                    if (!url.isEmpty()) urls.add(url);
                    break;
                }
                default:
                    break;
            }
        }

        Contact build(Context ctx, int fields) {
            boolean hasThumb = row.thumbUri != null && !row.thumbUri.isEmpty();
            int handle = 0;
            if ((fields & F_THUMBNAIL) != 0 && hasThumb) {
                Image img = decodeUri(ctx.getContentResolver(), Uri.parse(row.thumbUri), 0);
                if (img != null) handle = storeImage(img);
            }
            return new Contact(idOf(row.lookup, row.id), nz(row.name), given, middle, family, prefix, suffix, nickname,
                    org, title, new ArrayList<>(phones.values()), new ArrayList<>(emails.values()),
                    new ArrayList<>(addresses.values()), new ArrayList<>(urls), birthday, note, hasThumb, handle);
        }
    }

    private static String str(Cursor c, String col) {
        int i = c.getColumnIndex(col);
        if (i < 0 || c.isNull(i)) return "";
        String s = c.getString(i);
        return s != null ? s : "";
    }

    private static int intv(Cursor c, String col) {
        int i = c.getColumnIndex(col);
        if (i < 0 || c.isNull(i)) return 0;
        return c.getInt(i);
    }

    private static String idOf(String lookup, long id) {
        return nz(lookup) + "/" + id;
    }

    /** "2001-03-04", "--03-04" (no year), else the provider's text unchanged */
    private static String normalizeBirthday(String s) {
        if (s == null) return "";
        s = s.trim();
        if (s.matches("\\d{4}-\\d{2}-\\d{2}.*")) return s.substring(0, 10);
        if (s.matches("--\\d{2}-\\d{2}.*")) return s.substring(0, 7);
        if (s.matches("\\d{8}")) return s.substring(0, 4) + "-" + s.substring(4, 6) + "-" + s.substring(6, 8);
        return s;
    }

    private static String custom(String label, String fallback) {
        return label != null && !label.isEmpty() ? label : fallback;
    }

    private static String phoneLabel(int type, String label) {
        switch (type) {
            case CommonDataKinds.Phone.TYPE_MOBILE: return "mobile";
            case CommonDataKinds.Phone.TYPE_HOME: return "home";
            case CommonDataKinds.Phone.TYPE_WORK: return "work";
            case CommonDataKinds.Phone.TYPE_MAIN: return "main";
            case CommonDataKinds.Phone.TYPE_FAX_WORK: return "fax_work";
            case CommonDataKinds.Phone.TYPE_FAX_HOME: return "fax_home";
            case CommonDataKinds.Phone.TYPE_PAGER: return "pager";
            case CommonDataKinds.Phone.TYPE_CUSTOM: return custom(label, "other");
            default: return "other";
        }
    }

    private static int phoneType(String label) {
        switch (label == null ? "" : label.toLowerCase()) {
            case "mobile": case "iphone": return CommonDataKinds.Phone.TYPE_MOBILE;
            case "home": return CommonDataKinds.Phone.TYPE_HOME;
            case "work": return CommonDataKinds.Phone.TYPE_WORK;
            case "main": return CommonDataKinds.Phone.TYPE_MAIN;
            case "fax_work": return CommonDataKinds.Phone.TYPE_FAX_WORK;
            case "fax_home": return CommonDataKinds.Phone.TYPE_FAX_HOME;
            case "pager": return CommonDataKinds.Phone.TYPE_PAGER;
            case "": case "other": return CommonDataKinds.Phone.TYPE_OTHER;
            default: return CommonDataKinds.Phone.TYPE_CUSTOM;
        }
    }

    private static String emailLabel(int type, String label) {
        switch (type) {
            case CommonDataKinds.Email.TYPE_HOME: return "home";
            case CommonDataKinds.Email.TYPE_WORK: return "work";
            case CommonDataKinds.Email.TYPE_MOBILE: return "mobile";
            case CommonDataKinds.Email.TYPE_CUSTOM: return custom(label, "other");
            default: return "other";
        }
    }

    private static int emailType(String label) {
        switch (label == null ? "" : label.toLowerCase()) {
            case "home": return CommonDataKinds.Email.TYPE_HOME;
            case "work": return CommonDataKinds.Email.TYPE_WORK;
            case "mobile": return CommonDataKinds.Email.TYPE_MOBILE;
            case "": case "other": return CommonDataKinds.Email.TYPE_OTHER;
            default: return CommonDataKinds.Email.TYPE_CUSTOM;
        }
    }

    private static String postalLabel(int type, String label) {
        switch (type) {
            case CommonDataKinds.StructuredPostal.TYPE_HOME: return "home";
            case CommonDataKinds.StructuredPostal.TYPE_WORK: return "work";
            case CommonDataKinds.StructuredPostal.TYPE_CUSTOM: return custom(label, "other");
            default: return "other";
        }
    }

    private static int postalType(String label) {
        switch (label == null ? "" : label.toLowerCase()) {
            case "home": return CommonDataKinds.StructuredPostal.TYPE_HOME;
            case "work": return CommonDataKinds.StructuredPostal.TYPE_WORK;
            case "": case "other": return CommonDataKinds.StructuredPostal.TYPE_OTHER;
            default: return CommonDataKinds.StructuredPostal.TYPE_CUSTOM;
        }
    }

    private static final String[] CONTACT_PROJECTION = { ContactsContract.Contacts._ID,
            ContactsContract.Contacts.LOOKUP_KEY, ContactsContract.Contacts.DISPLAY_NAME_PRIMARY,
            ContactsContract.Contacts.PHOTO_THUMBNAIL_URI };

    private static Row rowOf(Cursor c) {
        return new Row(c.getLong(0), c.getString(1), c.getString(2), c.getString(3));
    }

    /** Loads the data rows of the given contacts in one query and returns a Builder per contact id. */
    private Map<Long, Builder> loadData(ContentResolver cr, List<Row> rows, int fields) {
        Map<Long, Builder> out = new LinkedHashMap<>();
        if (rows.isEmpty()) return out;
        StringBuilder in = new StringBuilder();
        for (Row r : rows) {
            out.put(r.id, new Builder(r));
            if (in.length() > 0) in.append(',');
            in.append(r.id);
        }
        List<String> mimes = new ArrayList<>();
        if ((fields & F_NAMES) != 0) {
            mimes.add(CommonDataKinds.StructuredName.CONTENT_ITEM_TYPE);
            mimes.add(CommonDataKinds.Nickname.CONTENT_ITEM_TYPE);
        }
        if ((fields & F_PHONES) != 0) mimes.add(CommonDataKinds.Phone.CONTENT_ITEM_TYPE);
        if ((fields & F_EMAILS) != 0) mimes.add(CommonDataKinds.Email.CONTENT_ITEM_TYPE);
        if ((fields & F_ADDRESSES) != 0) mimes.add(CommonDataKinds.StructuredPostal.CONTENT_ITEM_TYPE);
        if ((fields & F_ORGANIZATION) != 0) mimes.add(CommonDataKinds.Organization.CONTENT_ITEM_TYPE);
        if ((fields & F_BIRTHDAY) != 0) mimes.add(CommonDataKinds.Event.CONTENT_ITEM_TYPE);
        if ((fields & F_NOTE) != 0) mimes.add(CommonDataKinds.Note.CONTENT_ITEM_TYPE);
        if ((fields & F_URLS) != 0) mimes.add(CommonDataKinds.Website.CONTENT_ITEM_TYPE);
        if (mimes.isEmpty()) return out;
        StringBuilder sel = new StringBuilder(ContactsContract.Data.CONTACT_ID + " IN (" + in + ") AND "
                + ContactsContract.Data.MIMETYPE + " IN (");
        for (int i = 0; i < mimes.size(); i++) sel.append(i == 0 ? "?" : ",?");
        sel.append(')');
        try (Cursor c = cr.query(ContactsContract.Data.CONTENT_URI, null, sel.toString(),
                mimes.toArray(new String[0]), ContactsContract.Data.IS_SUPER_PRIMARY + " DESC, "
                        + ContactsContract.Data.IS_PRIMARY + " DESC, " + ContactsContract.Data._ID)) {
            if (c != null) {
                int ci = c.getColumnIndex(ContactsContract.Data.CONTACT_ID);
                while (c.moveToNext()) {
                    Builder b = out.get(c.getLong(ci));
                    if (b != null) b.addDataRow(c, fields);
                }
            }
        }
        return out;
    }

    private static final String SORT = ContactsContract.Contacts.DISPLAY_NAME_PRIMARY + " COLLATE LOCALIZED ASC";

    @Override
    public int contacts_query(Optional<ContactsQuery> options, GMFunction callback) {
        String search = "";
        int fields = F_DEFAULT, offset = 0, limit = 50;
        if (options != null && options.isPresent()) {
            ContactsQuery q = options.get();
            search = q.search().orElse("").trim();
            fields = q.fields().orElse(F_DEFAULT);
            offset = q.offset().orElse(0);
            limit = q.limit().orElse(50);
        }
        if (offset < 0 || limit < 1 || limit > MAX_LIMIT || (fields & ~F_ALL) != 0) {
            int e = fail(INVALID_ARGUMENT, "contacts_query: offset must be >= 0, limit 1.." + MAX_LIMIT + ", fields ContactsField flags");
            callOnce(callback, resultError(e, contacts_last_error()));
            return e;
        }
        final Context ctx = context();
        if (ctx == null) {
            int e = fail(NO_ACTIVITY, "The game's activity is not available yet");
            callOnce(callback, resultError(e, contacts_last_error()));
            return e;
        }
        if (!canRead(ctx)) {
            int e = fail(PERMISSION_DENIED, "No contacts permission: call contacts_request_permission first");
            callOnce(callback, resultError(e, contacts_last_error()));
            return e;
        }
        final String fSearch = search;
        final int fFields = fields, fOffset = offset, fLimit = limit;
        ioExecutor.execute(() -> {
            try {
                callOnce(callback, runQuery(ctx, fSearch, fFields, fOffset, fLimit));
            } catch (SecurityException ex) {
                int e = fail(PERMISSION_DENIED, "Contacts permission was revoked: " + ex.getMessage());
                callOnce(callback, resultError(e, contacts_last_error()));
            } catch (Exception ex) {
                int e = fail(FAILED, "contacts_query failed: " + ex.getMessage());
                callOnce(callback, resultError(e, contacts_last_error()));
            }
        });
        return OK;
    }

    private static final int MIN_PHONE_DIGITS = 4;

    /** The digits of a typed or stored phone number, as 0-9 (also from other scripts) */
    private static String digitsOf(String s) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; s != null && i < s.length(); i++) {
            int d = Character.digit(s.charAt(i), 10);
            if (d >= 0) sb.append(d);
        }
        return sb.toString();
    }

    /**
     * Phone.CONTENT_FILTER_URI only matches from the start of the stored number, so "5550301234" or the last four
     * digits would not find "+15550301234". When the search is written like a phone number, this compares digits only:
     * any part of the stored number matches, without the search's own leading zeros (00 or a national 0).
     */
    private static void addPhoneMatches(ContentResolver cr, String search, LinkedHashSet<Long> out) {
        for (int i = 0; i < search.length(); i++) {
            char ch = search.charAt(i);
            if (!Character.isDigit(ch) && !Character.isWhitespace(ch) && !Character.isSpaceChar(ch) && "+-().,/".indexOf(ch) < 0) return;
        }
        String wanted = digitsOf(search).replaceFirst("^0+", "");
        if (wanted.length() < MIN_PHONE_DIGITS) return;
        try (Cursor c = cr.query(CommonDataKinds.Phone.CONTENT_URI,
                new String[] { CommonDataKinds.Phone.CONTACT_ID, CommonDataKinds.Phone.NUMBER }, null, null, null)) {
            if (c != null) while (c.moveToNext()) if (digitsOf(c.getString(1)).contains(wanted)) out.add(c.getLong(0));
        }
    }

    private ContactsResult runQuery(Context ctx, String search, int fields, int offset, int limit) {
        ContentResolver cr = ctx.getContentResolver();
        List<Row> page = new ArrayList<>();
        int total;
        if (search.isEmpty()) {
            try (Cursor c = cr.query(ContactsContract.Contacts.CONTENT_URI, CONTACT_PROJECTION, null, null, SORT)) {
                if (c == null) throw new IllegalStateException("the contacts provider returned nothing");
                total = c.getCount();
                if (offset < total && c.moveToPosition(offset)) {
                    do { page.add(rowOf(c)); } while (page.size() < limit && c.moveToNext());
                }
            }
        } else {
            // Names (the filter URI also matches nicknames), then phone numbers and email addresses.
            LinkedHashMap<Long, Row> found = new LinkedHashMap<>();
            try (Cursor c = cr.query(Uri.withAppendedPath(ContactsContract.Contacts.CONTENT_FILTER_URI, Uri.encode(search)),
                    CONTACT_PROJECTION, null, null, SORT)) {
                if (c != null) while (c.moveToNext()) found.putIfAbsent(c.getLong(0), rowOf(c));
            }
            LinkedHashSet<Long> extra = new LinkedHashSet<>();
            if (search.matches(".*\\d.*")) {
                try (Cursor c = cr.query(Uri.withAppendedPath(CommonDataKinds.Phone.CONTENT_FILTER_URI, Uri.encode(search)),
                        new String[] { CommonDataKinds.Phone.CONTACT_ID }, null, null, null)) {
                    if (c != null) while (c.moveToNext()) extra.add(c.getLong(0));
                }
                addPhoneMatches(cr, search, extra);
            }
            try (Cursor c = cr.query(Uri.withAppendedPath(CommonDataKinds.Email.CONTENT_FILTER_URI, Uri.encode(search)),
                    new String[] { CommonDataKinds.Email.CONTACT_ID }, null, null, null)) {
                if (c != null) while (c.moveToNext()) extra.add(c.getLong(0));
            }
            extra.removeAll(found.keySet());
            if (!extra.isEmpty()) {
                StringBuilder in = new StringBuilder();
                for (Long id : extra) { if (in.length() > 0) in.append(','); in.append(id); }
                try (Cursor c = cr.query(ContactsContract.Contacts.CONTENT_URI, CONTACT_PROJECTION,
                        ContactsContract.Contacts._ID + " IN (" + in + ")", null, null)) {
                    if (c != null) while (c.moveToNext()) found.putIfAbsent(c.getLong(0), rowOf(c));
                }
            }
            List<Row> all = new ArrayList<>(found.values());
            final Collator collator = Collator.getInstance();
            Collections.sort(all, (a, b) -> collator.compare(nz(a.name), nz(b.name)));
            total = all.size();
            for (int i = offset; i < total && page.size() < limit; i++) page.add(all.get(i));
        }
        Map<Long, Builder> built = loadData(cr, page, fields);
        List<Contact> contacts = new ArrayList<>();
        for (Builder b : built.values()) contacts.add(b.build(ctx, fields));
        Log.i(LOG_TAG, "contacts_query: " + contacts.size() + " of " + total);
        return new ContactsResult(true, OK, "", false, contacts, total, offset, offset + contacts.size() < total);
    }

    /** The contact's current lookup URI, or null when it no longer exists */
    private static Uri resolve(ContentResolver cr, String id) {
        if (id == null) return null;
        int slash = id.lastIndexOf('/');
        if (slash <= 0 || slash == id.length() - 1) return null;
        long rowId;
        try { rowId = Long.parseLong(id.substring(slash + 1)); } catch (NumberFormatException e) { return null; }
        Uri lookupUri = ContactsContract.Contacts.getLookupUri(rowId, id.substring(0, slash));
        if (lookupUri == null) return null;
        try {
            return ContactsContract.Contacts.lookupContact(cr, lookupUri);
        } catch (IllegalArgumentException e) {
            return null;
        }
    }

    @Override
    public int contacts_get(String id, int fields, GMFunction callback) {
        if (id == null || id.isEmpty() || (fields & ~F_ALL) != 0) {
            int e = fail(INVALID_ARGUMENT, "contacts_get: id must be a contact id, fields ContactsField flags");
            callOnce(callback, resultError(e, contacts_last_error()));
            return e;
        }
        final Context ctx = context();
        if (ctx == null || !canRead(ctx)) {
            int e = ctx == null ? fail(NO_ACTIVITY, "The game's activity is not available yet")
                    : fail(PERMISSION_DENIED, "No contacts permission: call contacts_request_permission first");
            callOnce(callback, resultError(e, contacts_last_error()));
            return e;
        }
        ioExecutor.execute(() -> {
            try {
                ContentResolver cr = ctx.getContentResolver();
                Uri uri = resolve(cr, id);
                Row row = null;
                if (uri != null) {
                    try (Cursor c = cr.query(uri, CONTACT_PROJECTION, null, null, null)) {
                        if (c != null && c.moveToFirst()) row = rowOf(c);
                    }
                }
                if (row == null) {
                    int e = fail(NOT_FOUND, "No contact with that id");
                    callOnce(callback, resultError(e, contacts_last_error()));
                    return;
                }
                Map<Long, Builder> built = loadData(cr, Collections.singletonList(row), fields);
                List<Contact> list = new ArrayList<>();
                list.add(built.get(row.id).build(ctx, fields));
                callOnce(callback, new ContactsResult(true, OK, "", false, list, 1, 0, false));
            } catch (Exception ex) {
                int e = fail(ex instanceof SecurityException ? PERMISSION_DENIED : FAILED, "contacts_get failed: " + ex.getMessage());
                callOnce(callback, resultError(e, contacts_last_error()));
            }
        });
        return OK;
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Images
    // ---------------------------------------------------------------------------------------------------------------

    private int storeImage(Image img) {
        if (images.size() >= MAX_IMAGES) {
            fail(FAILED, "More than " + MAX_IMAGES + " contact images are held: free them with contacts_image_free");
            return 0;
        }
        int h = nextImage.getAndIncrement();
        images.put(h, img);
        return h;
    }

    /** Decodes a photo into RGBA bytes (contact photos are opaque, so premultiplied = straight alpha) */
    private static Image decodeStream(InputStream in, int maxSide) {
        if (in == null) return null;
        try {
            byte[] bytes = readAll(in);
            BitmapFactory.Options o = new BitmapFactory.Options();
            if (maxSide > 0) {
                o.inJustDecodeBounds = true;
                BitmapFactory.decodeByteArray(bytes, 0, bytes.length, o);
                int sample = 1;
                while (Math.max(o.outWidth, o.outHeight) / sample > maxSide) sample *= 2;
                o = new BitmapFactory.Options();
                o.inSampleSize = sample;
            }
            o.inPreferredConfig = Bitmap.Config.ARGB_8888;
            Bitmap bmp = BitmapFactory.decodeByteArray(bytes, 0, bytes.length, o);
            if (bmp == null) return null;
            if (bmp.getConfig() != Bitmap.Config.ARGB_8888) {
                Bitmap copy = bmp.copy(Bitmap.Config.ARGB_8888, false);
                bmp.recycle();
                bmp = copy;
            }
            ByteBuffer px = ByteBuffer.allocate(bmp.getWidth() * bmp.getHeight() * 4);
            bmp.copyPixelsToBuffer(px);   // ARGB_8888 is stored R, G, B, A in memory
            Image img = new Image(bmp.getWidth(), bmp.getHeight(), px.array());
            bmp.recycle();
            return img;
        } catch (Exception e) {
            Log.w(LOG_TAG, "Photo decode failed: " + e.getMessage());
            return null;
        } finally {
            try { in.close(); } catch (Exception ignored) { }
        }
    }

    private static byte[] readAll(InputStream in) throws java.io.IOException {
        java.io.ByteArrayOutputStream out = new java.io.ByteArrayOutputStream();
        byte[] buf = new byte[16384];
        int n;
        while ((n = in.read(buf)) > 0) {
            out.write(buf, 0, n);
            if (out.size() > 32 * 1024 * 1024) throw new java.io.IOException("photo too large");
        }
        return out.toByteArray();
    }

    private static Image decodeUri(ContentResolver cr, Uri uri, int maxSide) {
        try {
            return decodeStream(cr.openInputStream(uri), maxSide);
        } catch (Exception e) {
            return null;
        }
    }

    @Override
    public int contacts_get_thumbnail(String id, boolean full_size, GMFunction callback) {
        if (id == null || id.isEmpty()) {
            int e = fail(INVALID_ARGUMENT, "contacts_get_thumbnail: id must be a contact id");
            callOnce(callback, imageError(e, contacts_last_error()));
            return e;
        }
        final Context ctx = context();
        if (ctx == null || !canRead(ctx)) {
            int e = ctx == null ? fail(NO_ACTIVITY, "The game's activity is not available yet")
                    : fail(PERMISSION_DENIED, "No contacts permission: call contacts_request_permission first");
            callOnce(callback, imageError(e, contacts_last_error()));
            return e;
        }
        ioExecutor.execute(() -> {
            try {
                ContentResolver cr = ctx.getContentResolver();
                Uri uri = resolve(cr, id);
                if (uri == null) {
                    int e = fail(NOT_FOUND, "No contact with that id");
                    callOnce(callback, imageError(e, contacts_last_error()));
                    return;
                }
                Image img = decodeStream(ContactsContract.Contacts.openContactPhotoInputStream(cr, uri, full_size),
                        full_size ? MAX_FULL_PHOTO_SIDE : 0);
                if (img == null) {
                    callOnce(callback, new ContactsImageResult(true, OK, "", 0, 0, 0));   // no photo
                    return;
                }
                int h = storeImage(img);
                if (h == 0) {
                    callOnce(callback, imageError(FAILED, contacts_last_error()));
                    return;
                }
                callOnce(callback, new ContactsImageResult(true, OK, "", h, img.width, img.height));
            } catch (Exception ex) {
                int e = fail(ex instanceof SecurityException ? PERMISSION_DENIED : FAILED, "contacts_get_thumbnail failed: " + ex.getMessage());
                callOnce(callback, imageError(e, contacts_last_error()));
            }
        });
        return OK;
    }

    @Override
    public int contacts_image_width(int image) {
        Image img = images.get(image);
        return img != null ? img.width : fail(INVALID_HANDLE, "Unknown image handle " + image);
    }

    @Override
    public int contacts_image_height(int image) {
        Image img = images.get(image);
        return img != null ? img.height : fail(INVALID_HANDLE, "Unknown image handle " + image);
    }

    @Override
    public int contacts_image_read(int image, ByteBuffer buffer, int offset) {
        Image img = images.get(image);
        if (img == null) return fail(INVALID_HANDLE, "Unknown image handle " + image);
        if (buffer == null || offset < 0 || (long) offset + img.rgba.length > buffer.capacity())
            return fail(INVALID_ARGUMENT, "contacts_image_read: the buffer needs " + img.rgba.length + " bytes from offset " + offset);
        ByteBuffer dst = buffer.duplicate();
        dst.position(offset);
        dst.put(img.rgba);
        return img.rgba.length;
    }

    @Override
    public int contacts_image_free(int image) {
        return images.remove(image) != null ? OK : fail(INVALID_HANDLE, "Unknown image handle " + image);
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Watch
    // ---------------------------------------------------------------------------------------------------------------

    private void unregister(ContentObserver obs) {
        Context ctx = context();
        if (obs != null && ctx != null) {
            try { ctx.getContentResolver().unregisterContentObserver(obs); } catch (Exception ignored) { }
        }
    }

    /** Registers the provider observer once there is a watcher and READ_CONTACTS */
    private void ensureObserver() {
        Context ctx = context();
        if (ctx == null || !canRead(ctx)) return;
        synchronized (stateLock) {
            if (watchCallback == null || observer != null) return;
            observer = new ContentObserver(mainHandler) {
                private boolean scheduled = false;   // main thread only
                @Override
                public void onChange(boolean selfChange) {
                    // One provider change sends many notifications: report once per half second
                    if (scheduled) return;
                    scheduled = true;
                    mainHandler.postDelayed(() -> {
                        scheduled = false;
                        sendChange(0);
                    }, 500);
                }
            };
            try {
                ctx.getContentResolver().registerContentObserver(ContactsContract.Contacts.CONTENT_URI, true, observer);
            } catch (Exception e) {
                observer = null;
                fail(FAILED, "Could not watch the contacts: " + e.getMessage());
            }
        }
    }

    private void sendChange(int type) {
        GMFunction cb;
        synchronized (stateLock) { cb = watchCallback; }
        if (cb != null) cb.call(new ContactsChangeEvent(ContactsChangeType.from(type), permissionFor(context(), false)));
    }

    @Override
    public int contacts_watch(GMFunction callback) {
        GMFunction old;
        synchronized (stateLock) {
            old = watchCallback;
            watchCallback = callback;
            lastSeenPermission = permissionFor(context(), false);
        }
        if (old != null && old != callback) old.release();
        ensureObserver();
        return OK;
    }

    @Override
    public int contacts_unwatch() {
        GMFunction old;
        ContentObserver obs;
        synchronized (stateLock) {
            old = watchCallback; watchCallback = null;
            obs = observer; observer = null;
        }
        if (old != null) old.release();
        unregister(obs);
        return OK;
    }

    @Override
    public void onResume() {
        int now = permissionFor(context(), false);
        boolean changed;
        synchronized (stateLock) {
            changed = watchCallback != null && lastSeenPermission != -100 && lastSeenPermission != now;
            lastSeenPermission = now;
        }
        if (changed) sendChange(1);
        if (now == PERM_FULL) {
            ensureObserver();
        } else {
            ContentObserver obs;
            synchronized (stateLock) { obs = observer; observer = null; }
            unregister(obs);
        }
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Writing
    // ---------------------------------------------------------------------------------------------------------------

    private static boolean has(Optional<?> o) {
        return o != null && o.isPresent();
    }

    private static boolean anyName(ContactsInput in) {
        return has(in.given_name()) || has(in.middle_name()) || has(in.family_name()) || has(in.name_prefix())
                || has(in.name_suffix());
    }

    private static ContentProviderOperation.Builder insertData(long rawId, int backRef, String mime) {
        ContentProviderOperation.Builder b = ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI);
        if (backRef >= 0) b.withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, backRef);
        else b.withValue(ContactsContract.Data.RAW_CONTACT_ID, rawId);
        return b.withValue(ContactsContract.Data.MIMETYPE, mime);
    }

    private static boolean nonEmpty(Optional<String> o) {
        return o != null && o.isPresent() && !o.get().isEmpty();
    }

    /** Adds the insert operations for every field that is set (the name row only when none exists yet) */
    private static void addDataOps(ArrayList<ContentProviderOperation> ops, long rawId, int backRef, ContactsInput in,
                                   boolean nameRowExists) {
        if (anyName(in) && !nameRowExists) {
            ContentProviderOperation.Builder b = insertData(rawId, backRef, CommonDataKinds.StructuredName.CONTENT_ITEM_TYPE);
            in.given_name().ifPresent(v -> b.withValue(CommonDataKinds.StructuredName.GIVEN_NAME, v));
            in.middle_name().ifPresent(v -> b.withValue(CommonDataKinds.StructuredName.MIDDLE_NAME, v));
            in.family_name().ifPresent(v -> b.withValue(CommonDataKinds.StructuredName.FAMILY_NAME, v));
            in.name_prefix().ifPresent(v -> b.withValue(CommonDataKinds.StructuredName.PREFIX, v));
            in.name_suffix().ifPresent(v -> b.withValue(CommonDataKinds.StructuredName.SUFFIX, v));
            ops.add(b.build());
        }
        if (nonEmpty(in.nickname()))
            ops.add(insertData(rawId, backRef, CommonDataKinds.Nickname.CONTENT_ITEM_TYPE)
                    .withValue(CommonDataKinds.Nickname.NAME, in.nickname().get()).build());
        if (nonEmpty(in.organization()) || nonEmpty(in.job_title())) {
            ContentProviderOperation.Builder b = insertData(rawId, backRef, CommonDataKinds.Organization.CONTENT_ITEM_TYPE);
            in.organization().ifPresent(v -> b.withValue(CommonDataKinds.Organization.COMPANY, v));
            in.job_title().ifPresent(v -> b.withValue(CommonDataKinds.Organization.TITLE, v));
            ops.add(b.build());
        }
        if (has(in.phones())) for (ContactsPhone p : in.phones().get()) {
            if (p == null || nz(p.number()).isEmpty()) continue;
            int type = phoneType(p.label());
            ContentProviderOperation.Builder b = insertData(rawId, backRef, CommonDataKinds.Phone.CONTENT_ITEM_TYPE)
                    .withValue(CommonDataKinds.Phone.NUMBER, p.number()).withValue(CommonDataKinds.Phone.TYPE, type);
            if (type == CommonDataKinds.Phone.TYPE_CUSTOM) b.withValue(CommonDataKinds.Phone.LABEL, p.label());
            ops.add(b.build());
        }
        if (has(in.emails())) for (ContactsEmail e : in.emails().get()) {
            if (e == null || nz(e.address()).isEmpty()) continue;
            int type = emailType(e.label());
            ContentProviderOperation.Builder b = insertData(rawId, backRef, CommonDataKinds.Email.CONTENT_ITEM_TYPE)
                    .withValue(CommonDataKinds.Email.ADDRESS, e.address()).withValue(CommonDataKinds.Email.TYPE, type);
            if (type == CommonDataKinds.Email.TYPE_CUSTOM) b.withValue(CommonDataKinds.Email.LABEL, e.label());
            ops.add(b.build());
        }
        if (has(in.addresses())) for (ContactsAddress a : in.addresses().get()) {
            if (a == null) continue;
            int type = postalType(a.label());
            ContentProviderOperation.Builder b = insertData(rawId, backRef, CommonDataKinds.StructuredPostal.CONTENT_ITEM_TYPE)
                    .withValue(CommonDataKinds.StructuredPostal.TYPE, type)
                    .withValue(CommonDataKinds.StructuredPostal.STREET, nz(a.street()))
                    .withValue(CommonDataKinds.StructuredPostal.CITY, nz(a.city()))
                    .withValue(CommonDataKinds.StructuredPostal.REGION, nz(a.region()))
                    .withValue(CommonDataKinds.StructuredPostal.POSTCODE, nz(a.postcode()))
                    .withValue(CommonDataKinds.StructuredPostal.COUNTRY, nz(a.country()));
            if (!nz(a.formatted()).isEmpty()) b.withValue(CommonDataKinds.StructuredPostal.FORMATTED_ADDRESS, a.formatted());
            if (type == CommonDataKinds.StructuredPostal.TYPE_CUSTOM) b.withValue(CommonDataKinds.StructuredPostal.LABEL, a.label());
            ops.add(b.build());
        }
        if (has(in.urls())) for (String u : in.urls().get()) {
            if (u == null || u.isEmpty()) continue;
            ops.add(insertData(rawId, backRef, CommonDataKinds.Website.CONTENT_ITEM_TYPE)
                    .withValue(CommonDataKinds.Website.URL, u)
                    .withValue(CommonDataKinds.Website.TYPE, CommonDataKinds.Website.TYPE_OTHER).build());
        }
        if (nonEmpty(in.birthday()))
            ops.add(insertData(rawId, backRef, CommonDataKinds.Event.CONTENT_ITEM_TYPE)
                    .withValue(CommonDataKinds.Event.TYPE, CommonDataKinds.Event.TYPE_BIRTHDAY)
                    .withValue(CommonDataKinds.Event.START_DATE, in.birthday().get()).build());
        if (nonEmpty(in.note()))
            ops.add(insertData(rawId, backRef, CommonDataKinds.Note.CONTENT_ITEM_TYPE)
                    .withValue(CommonDataKinds.Note.NOTE, in.note().get()).build());
    }

    private static String badBirthday(ContactsInput in) {
        if (!has(in.birthday())) return null;
        String b = in.birthday().get();
        if (b.isEmpty() || b.matches("\\d{4}-\\d{2}-\\d{2}") || b.matches("--\\d{2}-\\d{2}")) return null;
        return "birthday must be \"YYYY-MM-DD\" or \"--MM-DD\"";
    }

    private static String contactIdOfRaw(ContentResolver cr, long rawId) {
        try (Cursor c = cr.query(ContactsContract.RawContacts.CONTENT_URI,
                new String[] { ContactsContract.RawContacts.CONTACT_ID },
                ContactsContract.RawContacts._ID + "=?", new String[] { String.valueOf(rawId) }, null)) {
            if (c == null || !c.moveToFirst()) return "";
            long contactId = c.getLong(0);
            try (Cursor k = cr.query(ContentUris.withAppendedId(ContactsContract.Contacts.CONTENT_URI, contactId),
                    new String[] { ContactsContract.Contacts.LOOKUP_KEY }, null, null, null)) {
                if (k == null || !k.moveToFirst()) return "";
                return idOf(k.getString(0), contactId);
            }
        }
    }

    @Override
    public int contacts_add(ContactsInput contact, GMFunction callback) {
        final Context ctx = context();
        int e = writeCheck(ctx);
        if (e == OK && contact == null) e = fail(INVALID_ARGUMENT, "contacts_add: contact must be a ContactsInput");
        if (e == OK) {
            String bad = badBirthday(contact);
            if (bad != null) e = fail(INVALID_ARGUMENT, "contacts_add: " + bad);
        }
        if (e != OK) {
            callOnce(callback, writeError(e, contacts_last_error(), ""));
            return e;
        }
        ioExecutor.execute(() -> {
            try {
                ContentResolver cr = ctx.getContentResolver();
                ArrayList<ContentProviderOperation> ops = new ArrayList<>();
                // The device's local account (no sync account): where the Contacts app keeps "Device" contacts
                ops.add(ContentProviderOperation.newInsert(ContactsContract.RawContacts.CONTENT_URI)
                        .withValue(ContactsContract.RawContacts.ACCOUNT_TYPE, null)
                        .withValue(ContactsContract.RawContacts.ACCOUNT_NAME, null).build());
                addDataOps(ops, -1, 0, contact, false);
                ContentProviderResult[] res = cr.applyBatch(ContactsContract.AUTHORITY, ops);
                long rawId = ContentUris.parseId(res[0].uri);
                String id = contactIdOfRaw(cr, rawId);
                callOnce(callback, new ContactsWriteResult(true, OK, "", id));
            } catch (Exception ex) {
                int err = fail(ex instanceof SecurityException ? PERMISSION_DENIED : FAILED, "contacts_add failed: " + ex.getMessage());
                callOnce(callback, writeError(err, contacts_last_error(), ""));
            }
        });
        return OK;
    }

    @Override
    public int contacts_update(String id, ContactsInput contact, GMFunction callback) {
        final Context ctx = context();
        int e = writeCheck(ctx);
        if (e == OK && (id == null || id.isEmpty() || contact == null))
            e = fail(INVALID_ARGUMENT, "contacts_update: id must be a contact id and contact a ContactsInput");
        if (e == OK) {
            String bad = badBirthday(contact);
            if (bad != null) e = fail(INVALID_ARGUMENT, "contacts_update: " + bad);
        }
        if (e != OK) {
            callOnce(callback, writeError(e, contacts_last_error(), id));
            return e;
        }
        ioExecutor.execute(() -> {
            try {
                ContentResolver cr = ctx.getContentResolver();
                Uri uri = resolve(cr, id);
                long contactId = uri != null ? ContentUris.parseId(uri) : -1;
                List<Long> raws = new ArrayList<>();
                if (contactId >= 0) {
                    try (Cursor c = cr.query(ContactsContract.RawContacts.CONTENT_URI,
                            new String[] { ContactsContract.RawContacts._ID },
                            ContactsContract.RawContacts.CONTACT_ID + "=? AND " + ContactsContract.RawContacts.DELETED + "=0",
                            new String[] { String.valueOf(contactId) }, ContactsContract.RawContacts._ID)) {
                        if (c != null) while (c.moveToNext()) raws.add(c.getLong(0));
                    }
                }
                if (raws.isEmpty()) {
                    int err = fail(NOT_FOUND, "No contact with that id");
                    callOnce(callback, writeError(err, contacts_last_error(), id));
                    return;
                }
                long target = raws.get(0);
                StringBuilder inRaw = new StringBuilder();
                for (Long r : raws) { if (inRaw.length() > 0) inRaw.append(','); inRaw.append(r); }
                ArrayList<ContentProviderOperation> ops = new ArrayList<>();

                // Names: change the columns that are set in the existing name row (or add one)
                boolean nameRow = false;
                if (anyName(contact)) {
                    long nameId = -1;
                    try (Cursor c = cr.query(ContactsContract.Data.CONTENT_URI, new String[] { ContactsContract.Data._ID },
                            ContactsContract.Data.RAW_CONTACT_ID + " IN (" + inRaw + ") AND " + ContactsContract.Data.MIMETYPE + "=?",
                            new String[] { CommonDataKinds.StructuredName.CONTENT_ITEM_TYPE }, ContactsContract.Data._ID)) {
                        if (c != null && c.moveToFirst()) nameId = c.getLong(0);
                    }
                    if (nameId >= 0) {
                        nameRow = true;
                        ContentProviderOperation.Builder b = ContentProviderOperation.newUpdate(
                                ContentUris.withAppendedId(ContactsContract.Data.CONTENT_URI, nameId));
                        // The display name is computed from these columns; drop the stored one so it is recomputed
                        b.withValue(CommonDataKinds.StructuredName.DISPLAY_NAME, null);
                        contact.given_name().ifPresent(v -> b.withValue(CommonDataKinds.StructuredName.GIVEN_NAME, v));
                        contact.middle_name().ifPresent(v -> b.withValue(CommonDataKinds.StructuredName.MIDDLE_NAME, v));
                        contact.family_name().ifPresent(v -> b.withValue(CommonDataKinds.StructuredName.FAMILY_NAME, v));
                        contact.name_prefix().ifPresent(v -> b.withValue(CommonDataKinds.StructuredName.PREFIX, v));
                        contact.name_suffix().ifPresent(v -> b.withValue(CommonDataKinds.StructuredName.SUFFIX, v));
                        ops.add(b.build());
                    }
                }
                // Every other field that is set replaces all rows of its kind
                List<String> replace = new ArrayList<>();
                if (has(contact.nickname())) replace.add(CommonDataKinds.Nickname.CONTENT_ITEM_TYPE);
                if (has(contact.organization()) || has(contact.job_title())) replace.add(CommonDataKinds.Organization.CONTENT_ITEM_TYPE);
                if (has(contact.phones())) replace.add(CommonDataKinds.Phone.CONTENT_ITEM_TYPE);
                if (has(contact.emails())) replace.add(CommonDataKinds.Email.CONTENT_ITEM_TYPE);
                if (has(contact.addresses())) replace.add(CommonDataKinds.StructuredPostal.CONTENT_ITEM_TYPE);
                if (has(contact.urls())) replace.add(CommonDataKinds.Website.CONTENT_ITEM_TYPE);
                if (has(contact.note())) replace.add(CommonDataKinds.Note.CONTENT_ITEM_TYPE);
                for (String mime : replace)
                    ops.add(ContentProviderOperation.newDelete(ContactsContract.Data.CONTENT_URI)
                            .withSelection(ContactsContract.Data.RAW_CONTACT_ID + " IN (" + inRaw + ") AND "
                                    + ContactsContract.Data.MIMETYPE + "=?", new String[] { mime }).build());
                if (has(contact.birthday()))
                    ops.add(ContentProviderOperation.newDelete(ContactsContract.Data.CONTENT_URI)
                            .withSelection(ContactsContract.Data.RAW_CONTACT_ID + " IN (" + inRaw + ") AND "
                                    + ContactsContract.Data.MIMETYPE + "=? AND " + CommonDataKinds.Event.TYPE + "=?",
                                    new String[] { CommonDataKinds.Event.CONTENT_ITEM_TYPE,
                                            String.valueOf(CommonDataKinds.Event.TYPE_BIRTHDAY) }).build());
                addDataOps(ops, target, -1, contact, nameRow);
                if (!ops.isEmpty()) cr.applyBatch(ContactsContract.AUTHORITY, ops);
                String newId = contactIdOfRaw(cr, target);
                callOnce(callback, new ContactsWriteResult(true, OK, "", newId.isEmpty() ? id : newId));
            } catch (Exception ex) {
                int err = fail(ex instanceof SecurityException ? PERMISSION_DENIED : FAILED, "contacts_update failed: " + ex.getMessage());
                callOnce(callback, writeError(err, contacts_last_error(), id));
            }
        });
        return OK;
    }

    @Override
    public int contacts_delete(String id, GMFunction callback) {
        final Context ctx = context();
        int e = writeCheck(ctx);
        if (e == OK && (id == null || id.isEmpty())) e = fail(INVALID_ARGUMENT, "contacts_delete: id must be a contact id");
        if (e != OK) {
            callOnce(callback, writeError(e, contacts_last_error(), id));
            return e;
        }
        ioExecutor.execute(() -> {
            try {
                ContentResolver cr = ctx.getContentResolver();
                Uri uri = resolve(cr, id);
                int n = uri != null ? cr.delete(uri, null, null) : 0;
                if (n <= 0) {
                    int err = fail(NOT_FOUND, "No contact with that id");
                    callOnce(callback, writeError(err, contacts_last_error(), id));
                    return;
                }
                callOnce(callback, new ContactsWriteResult(true, OK, "", id));
            } catch (Exception ex) {
                int err = fail(ex instanceof SecurityException ? PERMISSION_DENIED : FAILED, "contacts_delete failed: " + ex.getMessage());
                callOnce(callback, writeError(err, contacts_last_error(), id));
            }
        });
        return OK;
    }
}
