// The search text typed in get_string_async's dialog
if (async_load[? "id"] == search_request)
{
    search_request = -1;
    if (async_load[? "status"])
    {
        global.gc.list_search = string_trim(async_load[? "result"]);
        global.gc.list_offset = 0;
        load_page();
    }
}
