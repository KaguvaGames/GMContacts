// GMContacts autotest. Compiled in only with the "Autotest" build configuration (GC_AUTOTEST_BUILD).
//
// Safety: the full test ADDS, EDITS and DELETES contacts, so it runs only on an Android emulator or the iOS
// simulator, and only on fake contacts it creates itself (family name "Zz<run tag>"), which it deletes again even
// when a check fails. On a real phone it refuses and only logs why. macOS runs the "no data" checks (it never
// reads or writes the Mac's address book); Windows, Linux and the web run the "unsupported" checks.
// The test runner grants the permission beforehand (adb shell pm grant / xcrun simctl privacy grant), so no dialog
// waits for a tap. Output: <save folder>/gmcontacts_autotest_log.txt and the debug log, prefix [GMContacts autotest].

#macro GC_T_TIMEOUT_MS 15000

function gc_t_log(_line)
{
    show_debug_message("[GMContacts autotest] " + _line);
    array_push(global.gc.test_lines, _line);
    var _f = file_text_open_append(game_save_id + "gmcontacts_autotest_log.txt");
    if (_f >= 0)
    {
        file_text_write_string(_f, _line);
        file_text_writeln(_f);
        file_text_close(_f);
    }
}

function gc_check(_name, _cond, _detail = "")
{
    var _t = global.gc_t;
    if (_cond) _t.pass++; else _t.fail++;
    gc_t_log((_cond ? "PASS " : "FAIL ") + _name + (_cond || _detail == "" ? "" : "  (" + string(_detail) + ")"));
}

/// The callback every async step uses: stores the result and lets the next step run
function gc_t_done(_r)
{
    global.gc_t.r = _r;
    global.gc_t.wait = false;
}

/// Starts waiting for gc_t_done (the step's call must return Ok, else the wait is skipped)
function gc_t_wait(_ret, _name)
{
    var _t = global.gc_t;
    _t.r = undefined;
    _t.wait = true;
    _t.deadline = current_time + GC_T_TIMEOUT_MS;
    _t.call_ret = _ret;
    if (_ret != ContactsError.Ok)
    {
        // The callback was still called once with the failure; give it a frame to arrive
        _t.deadline = current_time + 3000;
    }
}

function gc_t_step(_name, _fn)
{
    array_push(global.gc_t.steps, { name: _name, fn: _fn });
}

/// Two steps: search for a phone number written another way, then check that Bob (and only Bob) is found, or nobody
function gc_t_phone_search(_what, _make, _expect_bob)
{
    var _ctx = { what: _what, make: _make, expect_bob: _expect_bob };
    gc_t_step("search phone: " + _what, method(_ctx, function()
    {
        var _q = new ContactsQuery();
        _q.search = make(global.gc_t.digits);
        gc_t_wait(contacts_query(_q, gc_t_done), "query");
    }));
    gc_t_step("search phone result: " + _what, method(_ctx, function()
    {
        var _r = global.gc_t.r;
        var _ok = !is_undefined(_r) && _r.success;
        if (_ok) _ok = expect_bob ? (_r.total == 1 && !is_undefined(gc_t_find(_r.contacts, "Bob"))) : (_r.total == 0);
        gc_check("search by phone, " + what + (expect_bob ? ": only Bob" : ": nobody"), _ok,
                 is_undefined(_r) ? "no answer" : "total " + string(_r.total) + " " + _r.message);
    }));
}

/// "full" (emulator / simulator), "nodata" (macOS), "unsupported" (no address book here) or "refused"
function gc_autotest_mode()
{
    if (!global.gc.ok) return "unsupported";
    if (!contacts_is_supported()) return "unsupported";
    switch (os_type)
    {
        case os_android:
        {
            var _info = os_get_info();
            var _hits = 0, _seen = "";
            var _keys = ["MODEL", "PRODUCT", "DEVICE", "HARDWARE", "FINGERPRINT", "BRAND", "MANUFACTURER"];
            for (var _i = 0; _i < array_length(_keys); _i++)
            {
                var _v = ds_map_find_value(_info, _keys[_i]);
                if (!is_string(_v)) continue;
                _seen += _keys[_i] + "=" + _v + " ";
                var _l = string_lower(_v);
                if (string_pos("sdk_gphone", _l) > 0 || string_pos("emulator", _l) > 0 || string_pos("ranchu", _l) > 0
                    || string_pos("goldfish", _l) > 0 || string_pos("generic", _l) > 0 || string_pos("emu64", _l) > 0)
                    _hits++;
            }
            ds_map_destroy(_info);
            if (_hits == 0) return "refused";
            gc_t_log("emulator: " + _seen);
            return "full";
        }
        case os_ios:
        {
            var _sim = environment_get_variable("SIMULATOR_DEVICE_NAME");
            if (_sim == "") return "refused";
            gc_t_log("simulator: " + _sim);
            return "full";
        }
        case os_macosx:
            return "nodata";
    }
    return "refused";
}

function gc_autotest_start()
{
    global.gc_t = { steps: [], i: 0, wait: false, r: undefined, deadline: 0, call_ret: 0, pass: 0, fail: 0,
                    ids: [], id_ada: "", id_bob: "", id_cy: "", tag: "", digits: "", two_perm: undefined, two_query: undefined, two_mixed: false, events: 0, mode: "", done: false, frames: 0, cur: "" };
    if (file_exists(game_save_id + "gmcontacts_autotest_log.txt")) file_delete(game_save_id + "gmcontacts_autotest_log.txt");
    gc_t_log("start os=" + string(os_type) + " " + (global.gc.ok ? contacts_get_version() : "GMContacts not available"));
    var _t = global.gc_t;
    _t.mode = gc_autotest_mode();
    gc_t_log("mode: " + _t.mode);
    if (_t.mode == "refused")
    {
        gc_t_log("REFUSED: not an emulator / simulator. The autotest adds and deletes contacts, so it never runs on a real device.");
        _t.done = true;
        return;
    }
    gc_autotest_common_steps();
    if (_t.mode == "unsupported") gc_autotest_unsupported_steps();
    else if (_t.mode == "nodata") gc_autotest_nodata_steps();
    else gc_autotest_full_steps();
}

function gc_autotest_step()
{
    var _t = global.gc_t;
    if (_t.done) return;
    _t.frames++;
    if (_t.frames < 30) return;   // let the runner settle
    if (_t.wait)
    {
        if (current_time < _t.deadline) return;
        _t.wait = false;
        _t.r = undefined;
        gc_check(_t.cur + ": callback arrived", false, "timed out");
    }
    if (_t.i >= array_length(_t.steps))
    {
        _t.done = true;
        gc_t_log("RESULT: " + string(_t.pass) + " passed, " + string(_t.fail) + " failed");
        gc_t_log("AUTOTEST DONE");
        // Desktop runs are driven by a script that waits for the game to quit; phones keep the results on screen
        if (os_browser == browser_not_a_browser && (os_type == os_windows || os_type == os_macosx || os_type == os_linux)) { game_end(); return; }
        if (room != rm_gc_tests) room_goto(rm_gc_tests);
        return;
    }
    var _s = _t.steps[_t.i++];
    _t.cur = _s.name;
    _s.fn();
}

// ---------------------------------------------------------------------------------------------------------------------
// Every platform
// ---------------------------------------------------------------------------------------------------------------------

function gc_autotest_common_steps()
{
    // Two callbacks alive at the same time must each get their own result. (On HTML5, extgen's ExtensionCore gave
    // every callback handle 0, so both packets went to the first function: tools/patch_extcore_web.pl.)
    gc_t_step("two callbacks at once", function()
    {
        if (!global.gc.ok) return;
        var _t = global.gc_t;
        _t.two_perm = undefined; _t.two_query = undefined; _t.two_mixed = false;
        var _on_perm = function(_r) {
            var _t = global.gc_t;
            if (is_instanceof(_r, ContactsPermissionResult)) _t.two_perm = _r; else _t.two_mixed = true;
            if (!is_undefined(_t.two_perm) && !is_undefined(_t.two_query)) _t.wait = false;
        };
        var _on_query = function(_r) {
            var _t = global.gc_t;
            if (is_instanceof(_r, ContactsResult)) _t.two_query = _r; else _t.two_mixed = true;
            if (!is_undefined(_t.two_perm) && !is_undefined(_t.two_query)) _t.wait = false;
        };
        contacts_request_permission(ContactsAccess.Read, _on_perm);
        var _q = new ContactsQuery();
        _q.limit = 0;                               // InvalidArgument (or Unsupported): answers without touching data
        contacts_query(_q, _on_query);
        _t.r = undefined;
        _t.wait = true;
        _t.deadline = current_time + GC_T_TIMEOUT_MS;
    });
    gc_t_step("two callbacks at once: check", function()
    {
        if (!global.gc.ok) return;
        var _t = global.gc_t;
        gc_check("two callbacks at once: each got its own result", !_t.two_mixed && !is_undefined(_t.two_perm) && !is_undefined(_t.two_query),
                 "mixed=" + string(_t.two_mixed) + " perm=" + string(!is_undefined(_t.two_perm)) + " query=" + string(!is_undefined(_t.two_query)));
        gc_check("two callbacks at once: strings arrive", !is_undefined(_t.two_query) && _t.two_query.message != "",
                 is_undefined(_t.two_query) ? "no result" : "empty message");
    });

    gc_t_step("basics", function()
    {
        if (!global.gc.ok) { gc_check("extension available", os_type == os_linux, "extension_exists false"); return; }
        var _v = contacts_get_version();
        gc_check("version names GMContacts", is_string(_v) && string_pos("GMContacts", _v) == 1, _v);
        gc_check("image_width of a bad handle is InvalidHandle", contacts_image_width(987654) == ContactsError.InvalidHandle);
        gc_check("image_free of a bad handle is InvalidHandle", contacts_image_free(987654) == ContactsError.InvalidHandle);
        var _b = buffer_create(16, buffer_fixed, 1);
        gc_check("image_read of a bad handle is InvalidHandle", contacts_image_read(987654, _b, 0) == ContactsError.InvalidHandle);
        buffer_delete(_b);
    });
}

// ---------------------------------------------------------------------------------------------------------------------
// Windows / Linux / the web: everything reports Unsupported and still calls back once
// ---------------------------------------------------------------------------------------------------------------------

function gc_autotest_unsupported_steps()
{
    if (!global.gc.ok) return;
    gc_t_step("unsupported flags", function()
    {
        gc_check("is_supported false", contacts_is_supported() == false);
        gc_check("write_is_enabled false", contacts_write_is_enabled() == false);
        gc_check("get_permission Unsupported", contacts_get_permission(ContactsAccess.Read) == ContactsPermission.Unsupported);
        if (os_type != os_browser) gc_check("picker_is_supported false", contacts_picker_is_supported() == false);
        else gc_t_log("info: browser picker_is_supported=" + string(contacts_picker_is_supported()));
    });
    gc_t_step("request_permission", function() { gc_t_wait(contacts_request_permission(ContactsAccess.Read, gc_t_done), "request_permission"); });
    gc_t_step("request_permission result", function()
    {
        var _r = global.gc_t.r;
        gc_check("request_permission returns Unsupported", global.gc_t.call_ret == ContactsError.Unsupported, global.gc_t.call_ret);
        gc_check("request_permission callback: Unsupported", !is_undefined(_r) && !_r.success && _r.error == ContactsError.Unsupported);
    });
    gc_t_step("query", function() { gc_t_wait(contacts_query(undefined, gc_t_done), "query"); });
    gc_t_step("query result", function()
    {
        var _r = global.gc_t.r;
        gc_check("query callback: Unsupported, no contacts", !is_undefined(_r) && !_r.success && _r.error == ContactsError.Unsupported && array_length(_r.contacts) == 0);
    });
    gc_t_step("add", function()
    {
        var _in = new ContactsInput();
        _in.given_name = "Nobody";
        gc_t_wait(contacts_add(_in, gc_t_done), "add");
    });
    gc_t_step("add result", function()
    {
        var _r = global.gc_t.r;
        gc_check("add callback: Unsupported", !is_undefined(_r) && !_r.success && _r.error == ContactsError.Unsupported);
    });
    if (os_type != os_browser)
    {
        gc_t_step("pick", function() { gc_t_wait(contacts_pick(ContactsField.Default, false, gc_t_done), "pick"); });
        gc_t_step("pick result", function()
        {
            var _r = global.gc_t.r;
            gc_check("pick callback: Unsupported", !is_undefined(_r) && !_r.success && _r.error == ContactsError.Unsupported);
        });
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// macOS: never touches the Mac's address book
// ---------------------------------------------------------------------------------------------------------------------

function gc_autotest_nodata_steps()
{
    gc_t_step("mac flags", function()
    {
        var _p = contacts_get_permission(ContactsAccess.Read);
        gc_t_log("info: macOS permission = " + gc_permission_name(_p));
        gc_check("get_permission is a ContactsPermission", _p >= ContactsPermission.NotDetermined && _p <= ContactsPermission.Full);
        gc_check("picker_is_supported false on macOS", contacts_picker_is_supported() == false);
    });
    gc_t_step("mac request_permission", function() { gc_t_wait(contacts_request_permission(ContactsAccess.Read, gc_t_done), "request_permission"); });
    gc_t_step("mac request_permission result", function()
    {
        var _r = global.gc_t.r;
        // The YoYo Runner has no NSContactsUsageDescription: the extension must refuse instead of letting macOS
        // close the game. An exported app with the key would show the dialog instead (not run here).
        gc_check("request_permission without NSContactsUsageDescription: MissingUsageDescription",
                 global.gc_t.call_ret == ContactsError.MissingUsageDescription && !is_undefined(_r) && _r.error == ContactsError.MissingUsageDescription,
                 string(global.gc_t.call_ret) + " " + contacts_last_error());
    });
    gc_t_step("mac bad query args", function()
    {
        var _q = new ContactsQuery();
        _q.limit = 0;
        gc_t_wait(contacts_query(_q, gc_t_done), "query");
    });
    gc_t_step("mac bad query args result", function()
    {
        var _r = global.gc_t.r;
        gc_check("query limit 0: InvalidArgument (returned and called back)", global.gc_t.call_ret == ContactsError.InvalidArgument && !is_undefined(_r) && _r.error == ContactsError.InvalidArgument);
    });
    gc_t_step("mac pick", function() { gc_t_wait(contacts_pick(ContactsField.Default, false, gc_t_done), "pick"); });
    gc_t_step("mac pick result", function()
    {
        var _r = global.gc_t.r;
        gc_check("pick on macOS: Unsupported", !is_undefined(_r) && _r.error == ContactsError.Unsupported);
    });
}

// ---------------------------------------------------------------------------------------------------------------------
// Android emulator / iOS simulator: fake contacts, created and deleted here
// ---------------------------------------------------------------------------------------------------------------------

function gc_t_phone(_label, _number) { var _p = new ContactsPhone(); _p.label = _label; _p.number = _number; return _p; }
function gc_t_email(_label, _address) { var _e = new ContactsEmail(); _e.label = _label; _e.address = _address; return _e; }

function gc_t_find(_contacts, _given)
{
    for (var _i = 0; _i < array_length(_contacts); _i++) if (_contacts[_i].given_name == _given) return _contacts[_i];
    return undefined;
}

function gc_autotest_full_steps()
{
    var _t = global.gc_t;
    _t.tag = "Zz" + string(floor(date_current_datetime() * 86400) mod 1000000);
    _t.digits = string(floor(date_current_datetime() * 86400) mod 10000);
    while (string_length(_t.digits) < 4) _t.digits = "0" + _t.digits;
    gc_t_log("run tag (family name of the fake contacts): " + _t.tag);

    gc_t_step("flags", function()
    {
        gc_check("is_supported", contacts_is_supported());
        gc_check("picker_is_supported", contacts_picker_is_supported());
        gc_check("write_is_enabled (demo option Enable writing)", contacts_write_is_enabled());
    });
    gc_t_step("request read+write", function() { gc_t_wait(contacts_request_permission(ContactsAccess.ReadWrite, gc_t_done), "request_permission"); });
    gc_t_step("request read+write result", function()
    {
        var _r = global.gc_t.r;
        gc_check("request_permission(ReadWrite) answers Full (granted by the runner)", !is_undefined(_r) && _r.success && _r.permission == ContactsPermission.Full,
                 is_undefined(_r) ? "no answer" : gc_error_name(_r.error) + " " + gc_permission_name(_r.permission) + " " + _r.message);
        gc_check("get_permission(Read) is Full", contacts_get_permission(ContactsAccess.Read) == ContactsPermission.Full);
    });
    gc_t_step("bad arguments", function()
    {
        var _q = new ContactsQuery();
        _q.limit = 501;
        gc_t_wait(contacts_query(_q, gc_t_done), "query");
    });
    gc_t_step("bad arguments result", function()
    {
        var _r = global.gc_t.r;
        gc_check("query limit 501: InvalidArgument returned and called back", global.gc_t.call_ret == ContactsError.InvalidArgument && !is_undefined(_r) && _r.error == ContactsError.InvalidArgument);
    });
    gc_t_step("bad birthday", function()
    {
        var _in = new ContactsInput();
        _in.given_name = "Bad";
        _in.birthday = "12/05/1990";
        gc_t_wait(contacts_add(_in, gc_t_done), "add");
    });
    gc_t_step("bad birthday result", function()
    {
        var _r = global.gc_t.r;
        gc_check("add with a malformed birthday: InvalidArgument, nothing added", global.gc_t.call_ret == ContactsError.InvalidArgument && !is_undefined(_r) && !_r.success);
    });
    gc_t_step("watch", function()
    {
        gc_check("watch returns Ok", contacts_watch(function(_ev) { if (_ev.type == ContactsChangeType.StoreChanged) global.gc_t.events++; }) == ContactsError.Ok);
    });

    // --- add three fake contacts
    gc_t_step("add Ada", function()
    {
        var _t = global.gc_t;
        var _in = new ContactsInput();
        _in.given_name = "Ada";
        _in.middle_name = "Q";
        _in.family_name = _t.tag;
        _in.nickname = "Countess";
        _in.organization = "GMContacts QA";
        _in.job_title = "Tester";
        _in.phones = [gc_t_phone("mobile", "+1555010" + _t.digits), gc_t_phone("work", "+1555020" + _t.digits)];
        _in.emails = [gc_t_email("home", "ada." + string_lower(_t.tag) + "@example.com")];
        var _a = new ContactsAddress();
        _a.label = "home"; _a.street = "1 Test Road"; _a.city = "Testville"; _a.region = "TS"; _a.postcode = "00001";
        _a.country = "Testland"; _a.formatted = "";
        _in.addresses = [_a];
        _in.urls = ["https://example.com/ada"];
        _in.birthday = "1990-05-12";
        gc_t_wait(contacts_add(_in, gc_t_done), "add");
    });
    gc_t_step("add Ada result", function()
    {
        var _r = global.gc_t.r;
        var _ok = !is_undefined(_r) && _r.success && _r.id != "";
        gc_check("add Ada", _ok, is_undefined(_r) ? "no answer" : gc_error_name(_r.error) + " " + _r.message);
        if (_ok) { array_push(global.gc_t.ids, _r.id); global.gc_t.id_ada = _r.id; }
    });
    gc_t_step("add Bob", function()
    {
        var _t = global.gc_t;
        var _in = new ContactsInput();
        _in.given_name = "Bob";
        _in.family_name = _t.tag;
        _in.phones = [gc_t_phone("home", "+1555030" + _t.digits)];
        _in.emails = [gc_t_email("work", "bob." + string_lower(_t.tag) + "@example.com")];
        _in.birthday = "--07-04";
        gc_t_wait(contacts_add(_in, gc_t_done), "add");
    });
    gc_t_step("add Bob result", function()
    {
        var _r = global.gc_t.r;
        var _ok = !is_undefined(_r) && _r.success && _r.id != "";
        gc_check("add Bob", _ok, is_undefined(_r) ? "no answer" : gc_error_name(_r.error) + " " + _r.message);
        if (_ok) { array_push(global.gc_t.ids, _r.id); global.gc_t.id_bob = _r.id; }
    });
    gc_t_step("add Cy", function()
    {
        var _in = new ContactsInput();
        _in.given_name = "Cy";
        _in.family_name = global.gc_t.tag;
        gc_t_wait(contacts_add(_in, gc_t_done), "add");
    });
    gc_t_step("add Cy result", function()
    {
        var _r = global.gc_t.r;
        var _ok = !is_undefined(_r) && _r.success && _r.id != "";
        gc_check("add Cy", _ok, is_undefined(_r) ? "no answer" : gc_error_name(_r.error) + " " + _r.message);
        if (_ok) { array_push(global.gc_t.ids, _r.id); global.gc_t.id_cy = _r.id; }
    });

    // --- query and search
    gc_t_step("search tag", function()
    {
        var _q = new ContactsQuery();
        _q.search = global.gc_t.tag;
        _q.fields = ContactsField.Default;
        gc_t_wait(contacts_query(_q, gc_t_done), "query");
    });
    gc_t_step("search tag result", function()
    {
        var _r = global.gc_t.r;
        var _ok = !is_undefined(_r) && _r.success;
        gc_check("search by family name: 3 matches", _ok && _r.total == 3 && array_length(_r.contacts) == 3,
                 _ok ? "total " + string(_r.total) : (is_undefined(_r) ? "no answer" : _r.message));
        if (!_ok) return;
        var _names = "";
        for (var _i = 0; _i < array_length(_r.contacts); _i++) _names += _r.contacts[_i].given_name + " ";
        gc_check("sorted by name: Ada Bob Cy", _names == "Ada Bob Cy ", _names);
        gc_check("has_more false on the last page", _r.has_more == false);
        var _ada = gc_t_find(_r.contacts, "Ada");
        gc_check("Ada: 2 phones, 1 email in Default fields", !is_undefined(_ada) && array_length(_ada.phones) == 2 && array_length(_ada.emails) == 1);
        gc_check("Default fields leave addresses out", !is_undefined(_ada) && array_length(_ada.addresses) == 0 && _ada.birthday == "");
        gc_check("display_name filled", !is_undefined(_ada) && string_pos("Ada", _ada.display_name) > 0, is_undefined(_ada) ? "" : _ada.display_name);
    });
    gc_t_step("page 1", function()
    {
        var _q = new ContactsQuery();
        _q.search = global.gc_t.tag;
        _q.limit = 2;
        gc_t_wait(contacts_query(_q, gc_t_done), "query");
    });
    gc_t_step("page 1 result", function()
    {
        var _r = global.gc_t.r;
        gc_check("paging: limit 2 gives 2 and has_more", !is_undefined(_r) && _r.success && array_length(_r.contacts) == 2 && _r.has_more && _r.total == 3);
    });
    gc_t_step("page 2", function()
    {
        var _q = new ContactsQuery();
        _q.search = global.gc_t.tag;
        _q.limit = 2;
        _q.offset = 2;
        gc_t_wait(contacts_query(_q, gc_t_done), "query");
    });
    gc_t_step("page 2 result", function()
    {
        var _r = global.gc_t.r;
        gc_check("paging: offset 2 gives Cy, no more", !is_undefined(_r) && _r.success && array_length(_r.contacts) == 1
                 && _r.contacts[0].given_name == "Cy" && !_r.has_more && _r.offset == 2);
    });
    gc_t_step("search phone", function()
    {
        var _q = new ContactsQuery();
        _q.search = "555030" + global.gc_t.digits;
        gc_t_wait(contacts_query(_q, gc_t_done), "query");
    });
    gc_t_step("search phone result", function()
    {
        var _r = global.gc_t.r;
        gc_check("search by phone number finds Bob", !is_undefined(_r) && _r.success && !is_undefined(gc_t_find(_r.contacts, "Bob")),
                 is_undefined(_r) ? "no answer" : "total " + string(_r.total) + " " + _r.message);
    });
    // The same number the ways people type it. Android's own filter only matches from the start of the stored number.
    gc_t_phone_search("international, with punctuation", function(_d) { return "+1 (555) 030-" + _d; }, true);
    gc_t_phone_search("the first digits", function(_d) { return "+1555030"; }, true);
    gc_t_phone_search("a leading 0", function(_d) { return "0555030" + _d; }, true);
    gc_t_phone_search("the last 7 digits", function(_d) { return "030" + _d; }, true);
    gc_t_phone_search("a number nobody has", function(_d) { return "777030" + _d; }, false);
    gc_t_step("search email", function()
    {
        var _q = new ContactsQuery();
        _q.search = "ada." + string_lower(global.gc_t.tag) + "@example.com";
        gc_t_wait(contacts_query(_q, gc_t_done), "query");
    });
    gc_t_step("search email result", function()
    {
        var _r = global.gc_t.r;
        gc_check("search by email finds Ada", !is_undefined(_r) && _r.success && !is_undefined(gc_t_find(_r.contacts, "Ada")),
                 is_undefined(_r) ? "no answer" : "total " + string(_r.total));
    });
    gc_t_step("all contacts", function()
    {
        var _q = new ContactsQuery();
        _q.limit = 500;
        _q.fields = ContactsField.Names;
        gc_t_wait(contacts_query(_q, gc_t_done), "query");
    });
    gc_t_step("all contacts result", function()
    {
        var _r = global.gc_t.r;
        gc_check("query without search: total >= 3", !is_undefined(_r) && _r.success && _r.total >= 3);
        if (!is_undefined(_r) && _r.success) gc_t_log("info: the address book holds " + string(_r.total) + " contact(s)");
    });

    // --- every field of one contact
    gc_t_step("get Ada", function()
    {
        if (global.gc_t.id_ada == "") { gc_check("get Ada", false, "Ada was not added"); return; }
        gc_t_wait(contacts_get(global.gc_t.id_ada, ContactsField.All & ~ContactsField.Note, gc_t_done), "get");
    });
    gc_t_step("get Ada result", function()
    {
        var _r = global.gc_t.r;
        if (is_undefined(_r) || !_r.success || array_length(_r.contacts) != 1) { gc_check("get Ada", false, is_undefined(_r) ? "no answer" : _r.message); return; }
        var _c = _r.contacts[0];
        gc_check("get: id round-trips", _c.id == global.gc_t.id_ada, _c.id);
        gc_check("get: names", _c.given_name == "Ada" && _c.middle_name == "Q" && _c.family_name == global.gc_t.tag && _c.nickname == "Countess",
                 _c.given_name + "|" + _c.middle_name + "|" + _c.family_name + "|" + _c.nickname);
        gc_check("get: organization and job title", _c.organization == "GMContacts QA" && _c.job_title == "Tester", _c.organization + "|" + _c.job_title);
        gc_check("get: phones with labels", array_length(_c.phones) == 2 && _c.phones[0].label == "mobile" && string_pos("010", string_replace_all(_c.phones[0].number, " ", "")) > 0,
                 array_length(_c.phones) > 0 ? _c.phones[0].label + " " + _c.phones[0].number : "none");
        gc_check("get: email", array_length(_c.emails) == 1 && _c.emails[0].label == "home", array_length(_c.emails) > 0 ? _c.emails[0].label : "none");
        gc_check("get: address", array_length(_c.addresses) == 1 && _c.addresses[0].city == "Testville" && _c.addresses[0].postcode == "00001" && _c.addresses[0].formatted != "",
                 array_length(_c.addresses) > 0 ? _c.addresses[0].city + "|" + _c.addresses[0].formatted : "none");
        gc_check("get: url", array_length(_c.urls) == 1 && _c.urls[0] == "https://example.com/ada");
        gc_check("get: birthday", _c.birthday == "1990-05-12", _c.birthday);
        gc_check("get: no photo", _c.has_thumbnail == false && _c.thumbnail == 0);
    });
    gc_t_step("get Bob", function()
    {
        if (global.gc_t.id_bob == "") return;
        gc_t_wait(contacts_get(global.gc_t.id_bob, ContactsField.Birthday | ContactsField.Names, gc_t_done), "get");
    });
    gc_t_step("get Bob result", function()
    {
        var _r = global.gc_t.r;
        gc_check("birthday without a year: --07-04", !is_undefined(_r) && _r.success && _r.contacts[0].birthday == "--07-04",
                 is_undefined(_r) || !_r.success ? "no answer" : _r.contacts[0].birthday);
    });
    gc_t_step("thumbnail", function()
    {
        if (global.gc_t.id_cy == "") return;
        gc_t_wait(contacts_get_thumbnail(global.gc_t.id_cy, false, gc_t_done), "get_thumbnail");
    });
    gc_t_step("thumbnail result", function()
    {
        var _r = global.gc_t.r;
        gc_check("get_thumbnail of a contact without photo: success, image 0", !is_undefined(_r) && _r.success && _r.image == 0);
    });

    // --- update
    gc_t_step("update Cy", function()
    {
        if (global.gc_t.id_cy == "") return;
        var _in = new ContactsInput();
        _in.given_name = "Cyd";
        _in.phones = [gc_t_phone("pager", "+1555040" + global.gc_t.digits)];
        _in.organization = "Updated Inc";
        gc_t_wait(contacts_update(global.gc_t.id_cy, _in, gc_t_done), "update");
    });
    gc_t_step("update Cy result", function()
    {
        var _r = global.gc_t.r;
        var _ok = !is_undefined(_r) && _r.success;
        gc_check("update Cy", _ok, is_undefined(_r) ? "no answer" : _r.message);
        if (_ok && _r.id != "" && _r.id != global.gc_t.id_cy)
        {
            // Android may give the contact a new lookup id after an edit: keep deleting the right one
            for (var _i = 0; _i < array_length(global.gc_t.ids); _i++) if (global.gc_t.ids[_i] == global.gc_t.id_cy) global.gc_t.ids[_i] = _r.id;
            global.gc_t.id_cy = _r.id;
        }
    });
    gc_t_step("get Cy", function()
    {
        if (global.gc_t.id_cy == "") return;
        gc_t_wait(contacts_get(global.gc_t.id_cy, ContactsField.Default | ContactsField.Organization, gc_t_done), "get");
    });
    gc_t_step("get Cy result", function()
    {
        var _r = global.gc_t.r;
        if (is_undefined(_r) || !_r.success) { gc_check("get Cy after update", false, is_undefined(_r) ? "no answer" : _r.message); return; }
        var _c = _r.contacts[0];
        gc_check("update: given name changed, family name kept", _c.given_name == "Cyd" && _c.family_name == global.gc_t.tag, _c.given_name + "|" + _c.family_name);
        gc_check("update: phones replaced", array_length(_c.phones) == 1 && _c.phones[0].label == "pager", array_length(_c.phones) > 0 ? _c.phones[0].label : "none");
        gc_check("update: organization set", _c.organization == "Updated Inc", _c.organization);
        gc_check("update: display_name follows", string_pos("Cyd", _c.display_name) > 0, _c.display_name);
    });

    gc_t_step("change events", function()
    {
        gc_check("watch: StoreChanged events arrived", global.gc_t.events > 0, string(global.gc_t.events));
        contacts_unwatch();
    });

    // --- delete (also the cleanup)
    gc_autotest_cleanup_steps();

    gc_t_step("deleted get", function()
    {
        if (global.gc_t.id_ada == "") return;
        gc_t_wait(contacts_get(global.gc_t.id_ada, ContactsField.Names, gc_t_done), "get");
    });
    gc_t_step("deleted get result", function()
    {
        var _r = global.gc_t.r;
        gc_check("get after delete: NotFound", !is_undefined(_r) && !_r.success && _r.error == ContactsError.NotFound,
                 is_undefined(_r) ? "no answer" : gc_error_name(_r.error));
    });
    gc_t_step("deleted search", function()
    {
        var _q = new ContactsQuery();
        _q.search = global.gc_t.tag;
        gc_t_wait(contacts_query(_q, gc_t_done), "query");
    });
    gc_t_step("deleted search result", function()
    {
        var _r = global.gc_t.r;
        gc_check("no fake contact left", !is_undefined(_r) && _r.success && _r.total == 0, is_undefined(_r) ? "no answer" : "total " + string(_r.total));
    });
    gc_t_step("delete unknown", function() { gc_t_wait(contacts_delete(global.gc_t.id_ada != "" ? global.gc_t.id_ada : "x/1", gc_t_done), "delete"); });
    gc_t_step("delete unknown result", function()
    {
        var _r = global.gc_t.r;
        gc_check("delete of a deleted contact: NotFound", !is_undefined(_r) && !_r.success && _r.error == ContactsError.NotFound,
                 is_undefined(_r) ? "no answer" : gc_error_name(_r.error));
    });
}

/// Deletes every contact this run added (one step per contact, so a failure cannot skip the rest)
function gc_autotest_cleanup_steps()
{
    for (var _k = 0; _k < 3; _k++)
    {
        gc_t_step("delete " + string(_k), method({ k: _k }, function()
        {
            var _ids = global.gc_t.ids;
            if (k >= array_length(_ids)) return;
            gc_t_wait(contacts_delete(_ids[k], gc_t_done), "delete");
        }));
        gc_t_step("delete " + string(_k) + " result", method({ k: _k }, function()
        {
            if (k >= array_length(global.gc_t.ids)) return;
            var _r = global.gc_t.r;
            gc_check("delete fake contact " + string(k + 1), !is_undefined(_r) && _r.success, is_undefined(_r) ? "no answer" : gc_error_name(_r.error) + " " + _r.message);
        }));
    }
}
