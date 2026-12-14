/// Tests page: the autotest's lines (Autotest build) or how to run it
var _y = 110;
gc_text(24, _y, "Tests", GC_COL_ACCENT, 3); _y += 64;
var _l = global.gc.test_lines;
if (array_length(_l) == 0)
{
    gc_text(24, _y, "The autotest runs only in the \"Autotest\" build configuration, and only on an Android emulator or the iOS simulator (it adds and deletes fake contacts). See TESTING.md.", GC_COL_DIM, 1.6, GC_W - 48);
    exit;
}
var _first = max(0, array_length(_l) - 28);
for (var _i = _first; _i < array_length(_l); _i++)
{
    var _s = _l[_i];
    var _col = string_pos("FAIL", _s) == 1 ? GC_COL_BAD : (string_pos("PASS", _s) == 1 ? GC_COL_OK : GC_COL_TEXT);
    gc_text(24, _y, _s, _col, 1.4, GC_W - 48);
    _y += 34;
}
