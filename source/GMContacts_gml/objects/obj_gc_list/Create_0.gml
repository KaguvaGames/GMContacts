/// List page: search and page through the address book (needs Read permission)
search_request = -1;     // get_string_async id
detail = undefined;      // the Contact shown in full
detail_sprite = -1;

/// Loads the page at global.gc.list_offset
load_page = function()
{
    if (global.gc.list_busy) return;
    var _q = new ContactsQuery();
    _q.search = global.gc.list_search;
    _q.fields = ContactsField.Default | ContactsField.Thumbnail;
    _q.offset = global.gc.list_offset;
    _q.limit = 8;
    global.gc.list_busy = true;
    contacts_query(_q, function(_r)
    {
        global.gc.list_busy = false;
        global.gc.list_sprites = gc_free_sprites(global.gc.list_sprites);
        if (!_r.success)
        {
            global.gc.list_page = [];
            gc_status("contacts_query: " + gc_error_name(_r.error) + " " + _r.message);
            return;
        }
        global.gc.list_page = _r.contacts;
        global.gc.list_total = _r.total;
        global.gc.list_more = _r.has_more;
        for (var _i = 0; _i < array_length(_r.contacts); _i++)
            array_push(global.gc.list_sprites, gc_image_to_sprite(_r.contacts[_i].thumbnail));
        gc_status(string(_r.total) + " contact(s)" + (global.gc.list_search != "" ? " match \"" + global.gc.list_search + "\"" : ""));
    });
};

if (global.gc.ok && contacts_is_supported()) load_page();
