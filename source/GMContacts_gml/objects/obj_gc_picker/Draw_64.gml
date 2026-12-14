/// Picker page: the system contact picker (no permission needed)
var _y = 110;
gc_text(24, _y, "System picker", GC_COL_ACCENT, 3); _y += 64;
if (!global.gc.ok) { gc_text(24, _y, "GMContacts is not available here."); exit; }
gc_text(24, _y, "Needs no permission: the user chooses what to share.", GC_COL_DIM, 1.5); _y += 44;

var _on_pick = function(_r)
{
    global.gc.picked_sprites = gc_free_sprites(global.gc.picked_sprites);
    global.gc.picked = [];
    if (!_r.success)
    {
        gc_status(_r.cancelled ? "picker closed" : "contacts_pick: " + gc_error_name(_r.error) + " " + _r.message);
        return;
    }
    global.gc.picked = _r.contacts;
    for (var _i = 0; _i < array_length(_r.contacts); _i++)
        array_push(global.gc.picked_sprites, gc_image_to_sprite(_r.contacts[_i].thumbnail));
    gc_status(string(array_length(_r.contacts)) + " contact(s) picked");
};

var _fields = ContactsField.Default | ContactsField.Addresses | ContactsField.Thumbnail;
var _can = contacts_picker_is_supported();
if (gc_button(16, _y, (GC_W - 48) / 2, 84, "Pick one", _can)) contacts_pick(_fields, false, _on_pick);
if (gc_button(32 + (GC_W - 48) / 2, _y, (GC_W - 48) / 2, 84, "Pick several", _can)) contacts_pick(_fields, true, _on_pick);
_y += 110;
if (!_can) { gc_text(24, _y, "No contact picker on this platform.", GC_COL_BAD); exit; }

for (var _i = 0; _i < array_length(global.gc.picked) && _y < GC_H - 260; _i++)
{
    var _c = global.gc.picked[_i];
    gc_panel(16, _y, GC_W - 32, 150);
    var _spr = global.gc.picked_sprites[_i];
    if (_spr >= 0) draw_sprite_stretched(_spr, 0, 28, _y + 15, 120, 120);
    var _x = (_spr >= 0) ? 164 : 32;
    gc_text(_x, _y + 12, _c.display_name == "" ? "(no name)" : _c.display_name);
    var _line = 52;
    if (array_length(_c.phones) > 0) { gc_text(_x, _y + _line, _c.phones[0].label + ": " + _c.phones[0].number, GC_COL_DIM, 1.5); _line += 30; }
    if (array_length(_c.emails) > 0) { gc_text(_x, _y + _line, _c.emails[0].label + ": " + _c.emails[0].address, GC_COL_DIM, 1.5); _line += 30; }
    if (array_length(_c.addresses) > 0) gc_text(_x, _y + _line, _c.addresses[0].formatted, GC_COL_DIM, 1.5, GC_W - _x - 40);
    _y += 166;
}
