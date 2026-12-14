/// GMContacts demo app: shared state, tabs, footer and the autotest driver. Persistent across the demo rooms.

display_set_gui_size(GC_W, GC_H);
if (os_type == os_windows || os_type == os_macosx || os_type == os_linux)
{
    window_set_size(GC_W / 2, GC_H / 2);
    window_center();
}

global.gc = {
    ok: extension_exists("GMContacts") && contacts_get_version() != undefined,
    status: "",
    // permission page
    perm_events: [],          // lines describing watch events and permission answers
    watching: false,
    // picker page
    picked: [],               // Contact structs
    picked_sprites: [],       // a sprite (or -1) per picked contact
    // list page
    list_search: "",
    list_offset: 0,
    list_page: [],
    list_sprites: [],
    list_total: 0,
    list_more: false,
    list_busy: false,
    list_selected: -1,
    // tests page
    test_lines: [],
};
window_set_caption("GMContacts demo");
if (global.gc.ok) show_debug_message("[GMContacts demo] " + contacts_get_version());
else gc_status("GMContacts is not available on this platform");

tabs = [["Permission", rm_gc_permission], ["Picker", rm_gc_picker], ["List", rm_gc_list], ["Tests", rm_gc_tests]];

// Autotest (Autotest build configuration only; see scr_gc_autotest)
autotest = GC_AUTOTEST_BUILD;
if (autotest) gc_autotest_start();
