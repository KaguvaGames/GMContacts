// GMContacts demo: a tiny immediate-mode UI (Draw GUI only) and shared helpers.
// Privacy: the demo shows contacts on screen only. It never sends, saves or logs them.

#macro GC_W 720
#macro GC_H 1280
#macro GC_TEXT_SCALE 2

#macro GC_COL_BG      make_colour_rgb(22, 24, 30)
#macro GC_COL_PANEL   make_colour_rgb(36, 40, 50)
#macro GC_COL_BTN     make_colour_rgb(52, 58, 72)
#macro GC_COL_BTN_HOT make_colour_rgb(72, 82, 104)
#macro GC_COL_ACCENT  make_colour_rgb(90, 200, 160)
#macro GC_COL_TEXT    make_colour_rgb(232, 234, 240)
#macro GC_COL_DIM     make_colour_rgb(140, 146, 160)
#macro GC_COL_OK      make_colour_rgb(110, 220, 120)
#macro GC_COL_BAD     make_colour_rgb(255, 110, 100)

// The autotest is compiled only into the "Autotest" build configuration, and even there it refuses to run
// anywhere but an Android emulator, the iOS simulator, or a platform without contacts (Windows, the web).
#macro GC_AUTOTEST_BUILD false
#macro Autotest:GC_AUTOTEST_BUILD true

/// Draws text at GUI coordinates (scaled default font)
function gc_text(_x, _y, _str, _col = GC_COL_TEXT, _scale = GC_TEXT_SCALE, _width = -1)
{
    draw_set_colour(_col);
    if (_width > 0) draw_text_ext_transformed(_x, _y, _str, 18, _width / _scale, _scale, _scale, 0);
    else draw_text_transformed(_x, _y, _str, _scale, _scale, 0);
    draw_set_colour(c_white);
}

/// A button: draws it and returns true on the frame it is pressed
function gc_button(_x, _y, _w, _h, _label, _enabled = true)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = _enabled && point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_enabled ? (_hot ? GC_COL_BTN_HOT : GC_COL_BTN) : GC_COL_PANEL);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 16, 16, false);
    draw_set_halign(fa_center); draw_set_valign(fa_middle);
    gc_text(_x + _w / 2, _y + _h / 2, _label, _enabled ? GC_COL_TEXT : GC_COL_DIM);
    draw_set_halign(fa_left); draw_set_valign(fa_top);
    return _hot && mouse_check_button_pressed(mb_left);
}

function gc_panel(_x, _y, _w, _h)
{
    draw_set_colour(GC_COL_PANEL);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 12, 12, false);
    draw_set_colour(c_white);
}

/// ContactsError -> its name
function gc_error_name(_e)
{
    switch (_e)
    {
        case ContactsError.Ok: return "Ok";
        case ContactsError.Unsupported: return "Unsupported";
        case ContactsError.PermissionDenied: return "PermissionDenied";
        case ContactsError.Busy: return "Busy";
        case ContactsError.NotFound: return "NotFound";
        case ContactsError.InvalidArgument: return "InvalidArgument";
        case ContactsError.Cancelled: return "Cancelled";
        case ContactsError.NoActivity: return "NoActivity";
        case ContactsError.Failed: return "Failed";
        case ContactsError.WriteDisabled: return "WriteDisabled";
        case ContactsError.InvalidHandle: return "InvalidHandle";
        case ContactsError.MissingUsageDescription: return "MissingUsageDescription";
    }
    return "error " + string(_e);
}

/// ContactsPermission -> its name
function gc_permission_name(_p)
{
    switch (_p)
    {
        case ContactsPermission.Unsupported: return "Unsupported";
        case ContactsPermission.NotDetermined: return "NotDetermined";
        case ContactsPermission.Denied: return "Denied";
        case ContactsPermission.Restricted: return "Restricted";
        case ContactsPermission.Limited: return "Limited";
        case ContactsPermission.Full: return "Full";
    }
    return "permission " + string(_p);
}

/// Sets the footer line
function gc_status(_str)
{
    global.gc.status = _str;
}

/// Turns a contacts image handle into a sprite (and frees the handle). Returns -1 when there is none.
function gc_image_to_sprite(_image)
{
    if (_image <= 0) return -1;
    var _w = contacts_image_width(_image), _h = contacts_image_height(_image);
    if (_w <= 0 || _h <= 0) { contacts_image_free(_image); return -1; }
    var _buf = buffer_create(_w * _h * 4, buffer_fixed, 1);
    var _n = contacts_image_read(_image, _buf, 0);
    contacts_image_free(_image);
    if (_n != _w * _h * 4) { buffer_delete(_buf); return -1; }
    var _surf = surface_create(_w, _h);
    buffer_set_surface(_buf, _surf, 0);
    var _spr = sprite_create_from_surface(_surf, 0, 0, _w, _h, false, false, 0, 0);
    surface_free(_surf);
    buffer_delete(_buf);
    return _spr;
}

/// One line describing a contact: name, first phone, first email
function gc_contact_line(_c)
{
    var _s = _c.display_name;
    if (_s == "") _s = "(no name)";
    if (array_length(_c.phones) > 0) _s += "   " + _c.phones[0].number;
    if (array_length(_c.emails) > 0) _s += "   " + _c.emails[0].address;
    return _s;
}

/// Frees the sprites in an array of { sprite } and empties it
function gc_free_sprites(_arr)
{
    for (var _i = 0; _i < array_length(_arr); _i++)
        if (_arr[_i] >= 0 && sprite_exists(_arr[_i])) sprite_delete(_arr[_i]);
    return [];
}
