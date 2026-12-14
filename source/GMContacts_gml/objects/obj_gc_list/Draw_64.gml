var _y = 110;
gc_text(24, _y, "Address book", GC_COL_ACCENT, 3); _y += 64;
if (!global.gc.ok || !contacts_is_supported()) { gc_text(24, _y, "No address book on this platform.", GC_COL_BAD); exit; }
var _perm = contacts_get_permission(ContactsAccess.Read);
if (_perm != ContactsPermission.Full && _perm != ContactsPermission.Limited)
{
    gc_text(24, _y, "Needs Read permission (" + gc_permission_name(_perm) + "): see the Permission tab.", GC_COL_BAD, 2, GC_W - 48);
    exit;
}
if (_perm == ContactsPermission.Limited) { gc_text(24, _y, "Limited access: only the shared contacts show.", GC_COL_DIM, 1.5); _y += 34; }

// A contact shown in full
if (!is_undefined(detail))
{
    if (gc_button(16, _y, 200, 72, "< Back"))
    {
        detail = undefined;
        if (detail_sprite >= 0) { sprite_delete(detail_sprite); detail_sprite = -1; }
        exit;
    }
    _y += 92;
    var _c = detail;
    if (detail_sprite >= 0) { draw_sprite_stretched(detail_sprite, 0, GC_W - 236, _y, 200, 200); }
    gc_text(24, _y, _c.display_name, GC_COL_TEXT, 2.5, GC_W - 280); _y += 56;
    var _lines = [];
    var _name = string_trim(_c.name_prefix + " " + _c.given_name + " " + _c.middle_name + " " + _c.family_name + " " + _c.name_suffix);
    if (_name != "") array_push(_lines, "name: " + _name);
    if (_c.nickname != "") array_push(_lines, "nickname: " + _c.nickname);
    if (_c.organization != "" || _c.job_title != "") array_push(_lines, "work: " + _c.job_title + " " + _c.organization);
    if (_c.birthday != "") array_push(_lines, "birthday: " + _c.birthday);
    for (var _i = 0; _i < array_length(_c.phones); _i++) array_push(_lines, _c.phones[_i].label + ": " + _c.phones[_i].number);
    for (var _i = 0; _i < array_length(_c.emails); _i++) array_push(_lines, _c.emails[_i].label + ": " + _c.emails[_i].address);
    for (var _i = 0; _i < array_length(_c.addresses); _i++) array_push(_lines, _c.addresses[_i].label + ": " + _c.addresses[_i].formatted);
    for (var _i = 0; _i < array_length(_c.urls); _i++) array_push(_lines, "web: " + _c.urls[_i]);
    for (var _i = 0; _i < array_length(_lines) && _y < GC_H - 180; _i++) { gc_text(24, _y, _lines[_i], GC_COL_TEXT, 1.6, GC_W - 280); _y += 44; }
    exit;
}

// Search + paging
if (gc_button(16, _y, GC_W - 32, 76, global.gc.list_search == "" ? "Search..." : "Search: " + global.gc.list_search))
{
    search_request = get_string_async("Name, phone or email (empty: everyone)", global.gc.list_search);
}
_y += 92;
var _bw = (GC_W - 64) / 3;
if (gc_button(16, _y, _bw, 72, "< Prev", global.gc.list_offset > 0 && !global.gc.list_busy))
{
    global.gc.list_offset = max(0, global.gc.list_offset - 8);
    load_page();
}
if (gc_button(32 + _bw, _y, _bw, 72, "Reload", !global.gc.list_busy)) load_page();
if (gc_button(48 + _bw * 2, _y, _bw, 72, "Next >", global.gc.list_more && !global.gc.list_busy))
{
    global.gc.list_offset += 8;
    load_page();
}
_y += 88;
var _n = array_length(global.gc.list_page);
gc_text(24, _y, global.gc.list_busy ? "loading..." : (_n == 0 ? "no contacts" : string(global.gc.list_offset + 1) + "-" + string(global.gc.list_offset + _n) + " of " + string(global.gc.list_total)), GC_COL_DIM, 1.5);
_y += 36;
for (var _i = 0; _i < _n; _i++)
{
    var _c = global.gc.list_page[_i];
    var _spr = (_i < array_length(global.gc.list_sprites)) ? global.gc.list_sprites[_i] : -1;
    if (gc_button(16, _y, GC_W - 32, 96, ""))
    {
        // Tap: load every field and the full-size photo of that contact
        var _id = _c.id;
        contacts_get(_id, ContactsField.All & ~ContactsField.Note, function(_r)
        {
            if (!instance_exists(obj_gc_list)) return;
            if (!_r.success) { gc_status("contacts_get: " + gc_error_name(_r.error) + " " + _r.message); return; }
            obj_gc_list.detail = _r.contacts[0];
            obj_gc_list.detail_sprite = gc_image_to_sprite(_r.contacts[0].thumbnail);
        });
    }
    if (_spr >= 0) draw_sprite_stretched(_spr, 0, 28, _y + 12, 72, 72);
    gc_text(_spr >= 0 ? 116 : 32, _y + 30, gc_contact_line(_c), GC_COL_TEXT, 1.6, GC_W - 160);
    _y += 106;
}
