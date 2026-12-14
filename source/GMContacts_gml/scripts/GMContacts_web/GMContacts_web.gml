// GMContacts on HTML5 (Contact Picker API, extensions/GMContacts/GMContacts.js): two fixes for extgen's generated
// code in the web runner. This script is part of the extension (copy it with GMContacts_API). Its code runs once at
// game start. Same fixes as GMRtMidi / GMSensors / GMMaps (extgen has no web target; they belong in its templates).
//
// 1) GMContacts_API hands the extension function __GMContacts_invocation_handler to ExtensionCore's callback
//    dispatcher as a value. The HTML5 compiler turns an extension function used as a value into a variable lookup on
//    `self`, so the dispatcher got undefined and its first tick stopped the game ("unable to call function undefined").
//    The dispatcher is a static made on first use: making it here, inside a struct whose field of that name holds a
//    real function, gives it a callable handler.
// 2) buffer_read(buffer_string) on HTML5 stops at the buffer's used size, and bytes written by the extension's
//    JavaScript don't move it: every string in a callback came back "" and the next packet was read out of step.
//    The wrapper sets the callback buffer's used size to its full size before every dispatch, so it still holds after
//    ExtensionCore grows the buffer for a big result (a multi-pick). GMContacts returns nothing through the return buffer.
// (A third fix, unique callback handles in a browser, is in ExtensionCore_api: GMRtMidi's tools/patch_extcore_web.pl.)
if (os_browser != browser_not_a_browser && extension_exists("GMContacts"))
{
    with ({ __GMContacts_invocation_handler: function(_address, _size)
            {
                var _async = __ext_core_get_async_buffer();
                buffer_set_used_size(_async, buffer_get_size(_async));
                return __GMContacts_invocation_handler(_address, _size);
            } })
    {
        __GMContacts_get_dispatcher();
    }
}
