// Tabs
var _w = GC_W / array_length(tabs);
for (var _i = 0; _i < array_length(tabs); _i++)
{
    var _t = tabs[_i];
    var _sel = (room == _t[1]);
    if (gc_button(_i * _w + 6, 12, _w - 12, 72, (_sel ? "> " : "") + _t[0]) && !_sel) room_goto(_t[1]);
}
// Footer
gc_panel(8, GC_H - 120, GC_W - 16, 112);
gc_text(20, GC_H - 112, global.gc.ok ? contacts_get_version() : "GMContacts: not available", GC_COL_DIM, 1.5);
gc_text(20, GC_H - 84, global.gc.status, GC_COL_TEXT, 1.5, GC_W - 40);
