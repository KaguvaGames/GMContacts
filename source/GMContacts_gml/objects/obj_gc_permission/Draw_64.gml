/// Permission page: status, the request buttons, settings, and change notifications
var _y = 110;
gc_text(24, _y, "Permission", GC_COL_ACCENT, 3); _y += 64;
if (!global.gc.ok) { gc_text(24, _y, "GMContacts is not available here."); exit; }

var _read = contacts_get_permission(ContactsAccess.Read);
var _rw = contacts_get_permission(ContactsAccess.ReadWrite);
gc_panel(16, _y, GC_W - 32, 200);
gc_text(32, _y + 14, "Read:        " + gc_permission_name(_read), _read == ContactsPermission.Full || _read == ContactsPermission.Limited ? GC_COL_OK : GC_COL_TEXT);
gc_text(32, _y + 54, "Read/write:  " + gc_permission_name(_rw));
gc_text(32, _y + 94, "Address book: " + (contacts_is_supported() ? "yes" : "no") + "   picker: " + (contacts_picker_is_supported() ? "yes" : "no"));
gc_text(32, _y + 134, "Writing enabled: " + (contacts_write_is_enabled() ? "yes" : "no (option \"Enable writing\")"), GC_COL_DIM);
_y += 224;

var _on_answer = function(_r)
{
    var _line = _r.success ? "answer: " + gc_permission_name(_r.permission) : "failed: " + gc_error_name(_r.error) + " " + _r.message;
    array_push(global.gc.perm_events, _line);
    gc_status(_line);
};

if (gc_button(16, _y, GC_W - 32, 84, "Request read access"))
{
    contacts_request_permission(ContactsAccess.Read, _on_answer);
}
_y += 100;
if (gc_button(16, _y, GC_W - 32, 84, "Request read + write access", contacts_write_is_enabled()))
{
    contacts_request_permission(ContactsAccess.ReadWrite, _on_answer);
}
_y += 100;
if (gc_button(16, _y, (GC_W - 48) / 2, 84, "Open settings"))
{
    var _e = contacts_open_settings();
    if (_e != ContactsError.Ok) gc_status("contacts_open_settings: " + gc_error_name(_e) + " " + contacts_last_error());
}
if (gc_button(32 + (GC_W - 48) / 2, _y, (GC_W - 48) / 2, 84, "Limited picker"))
{
    contacts_manage_limited_access(_on_answer);
}
_y += 100;
if (gc_button(16, _y, GC_W - 32, 84, global.gc.watching ? "Stop watching changes" : "Watch changes"))
{
    if (global.gc.watching)
    {
        contacts_unwatch();
        global.gc.watching = false;
    }
    else
    {
        var _e = contacts_watch(function(_ev)
        {
            var _what = (_ev.type == ContactsChangeType.StoreChanged) ? "address book changed" : "permission changed";
            array_push(global.gc.perm_events, _what + " (read: " + gc_permission_name(_ev.permission) + ")");
        });
        global.gc.watching = (_e == ContactsError.Ok);
        if (_e != ContactsError.Ok) gc_status("contacts_watch: " + gc_error_name(_e) + " " + contacts_last_error());
    }
}
_y += 110;

gc_text(24, _y, "Events", GC_COL_DIM); _y += 40;
var _ev = global.gc.perm_events;
var _first = max(0, array_length(_ev) - 8);
for (var _i = _first; _i < array_length(_ev); _i++) { gc_text(24, _y, _ev[_i], GC_COL_TEXT, 1.5, GC_W - 48); _y += 36; }
