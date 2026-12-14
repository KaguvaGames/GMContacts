// GMContacts for HTML5: the Contact Picker API (navigator.contacts.select; Chrome on Android).
//
// GMContacts' GML wrappers (scripts/GMContacts_API, made by extgen) are shared by every platform: they write each
// call's arguments into an ExtensionCore buffer and pass its address. In the browser runner buffer_get_address gives
// the buffer's ArrayBuffer, so this file reads the same wire format the native code reads (little endian; string =
// u32 length + bytes + NUL; bool = 1 byte; optional = presence byte; struct = fields in order; callback = u64 handle).
// Callbacks are queued here and handed to ExtensionCore's dispatcher through __EXT_NATIVE__GMContacts_invocation_handler,
// which GML polls every frame: the same path as on Android and iOS.
//
// Only the picker exists on the web: there is no address book API. Everything else reports Unsupported, and every
// async call still calls its callback once. Privacy: nothing here logs or stores contact data.

var GMContacts = (function () {
    "use strict";

    var VERSION = "GMContacts 1.0.0 (html5)";

    // ContactsError
    var OK = 0, UNSUPPORTED = -1, BUSY = -3, INVALID_ARGUMENT = -5, CANCELLED = -6, FAILED = -8,
        INVALID_HANDLE = -10;
    var PERM_UNSUPPORTED = -1;
    // ContactsField
    var F_NAMES = 1, F_PHONES = 2, F_EMAILS = 4, F_ADDRESSES = 8, F_THUMBNAIL = 256, F_ALL = 511;
    // Codec ids (the order of __GMContacts_get_decoders in GMContacts_API.gml)
    var C_PERMISSION_RESULT = 4, C_IMAGE_RESULT = 5, C_WRITE_RESULT = 6, C_CONTACT = 8, C_RESULT = 10;
    // ExtensionCore wire tags
    var T_ARRAY = 254, T_TYPED_STRUCT = 249;

    var state = {
        lastError: "",
        packets: [],          // Uint8Array per queued callback command
        queuedBuffers: [],    // buffers passed with __GMContacts_queue_buffer, consumed by the next call
        images: {},           // handle -> { width, height, rgba: Uint8Array }
        nextImage: 1,
        picking: false,
        warnedAddress: false
    };

    var enc = new TextEncoder();
    var dec = new TextDecoder();

    function fail(code, message) {
        state.lastError = message;
        console.warn("GMContacts: " + message);
        return code;
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Reading arguments
    // ---------------------------------------------------------------------------------------------------------------

    function toArrayBuffer(ptr) {
        if (ptr instanceof ArrayBuffer) return ptr;
        if (ptr && ptr.buffer instanceof ArrayBuffer) return ptr.buffer;
        if (ptr && ptr.m_pRAWUnderlyingBuffer instanceof ArrayBuffer) return ptr.m_pRAWUnderlyingBuffer;
        if (!state.warnedAddress) {
            state.warnedAddress = true;
            console.error("GMContacts: buffer_get_address did not give an ArrayBuffer in this runner");
        }
        return null;
    }

    function Reader(ptr) {
        var ab = toArrayBuffer(ptr);
        this.ok = ab !== null;
        this.view = this.ok ? new DataView(ab) : null;
        this.bytes = this.ok ? new Uint8Array(ab) : null;
        this.pos = 0;
    }
    Reader.prototype.u8 = function () { return this.view.getUint8(this.pos++); };
    Reader.prototype.bool = function () { return this.u8() !== 0; };
    Reader.prototype.i32 = function () { var v = this.view.getInt32(this.pos, true); this.pos += 4; return v; };
    Reader.prototype.u32 = function () { var v = this.view.getUint32(this.pos, true); this.pos += 4; return v; };
    Reader.prototype.u64 = function () { var v = this.view.getBigUint64(this.pos, true); this.pos += 8; return v; };
    Reader.prototype.str = function () {
        var n = this.u32();
        var s = dec.decode(this.bytes.subarray(this.pos, this.pos + n));
        this.pos += n + 1;   // + NUL written by buffer_write(buffer_string)
        return s;
    };

    // ---------------------------------------------------------------------------------------------------------------
    // Writing callback payloads
    // ---------------------------------------------------------------------------------------------------------------

    function Writer() { this.parts = []; this.size = 0; }
    Writer.prototype.push = function (arr) { this.parts.push(arr); this.size += arr.length; };
    Writer.prototype.u8 = function (v) { this.push(new Uint8Array([v & 255])); };
    Writer.prototype.bool = function (v) { this.u8(v ? 1 : 0); };
    Writer.prototype.u16 = function (v) { var b = new Uint8Array(2); new DataView(b.buffer).setUint16(0, v, true); this.push(b); };
    Writer.prototype.i32 = function (v) { var b = new Uint8Array(4); new DataView(b.buffer).setInt32(0, v | 0, true); this.push(b); };
    Writer.prototype.u32 = function (v) { var b = new Uint8Array(4); new DataView(b.buffer).setUint32(0, v >>> 0, true); this.push(b); };
    Writer.prototype.u64 = function (v) { var b = new Uint8Array(8); new DataView(b.buffer).setBigUint64(0, BigInt(v), true); this.push(b); };
    Writer.prototype.str = function (s) {
        var b = enc.encode(s == null ? "" : String(s));
        this.u32(b.length); this.push(b); this.u8(0);
    };
    Writer.prototype.bytesOut = function () {
        var out = new Uint8Array(this.size), o = 0;
        for (var i = 0; i < this.parts.length; i++) { out.set(this.parts[i], o); o += this.parts[i].length; }
        return out;
    };

    function writeContact(w, c) {
        w.str(c.id); w.str(c.display_name); w.str(c.given_name); w.str(c.middle_name); w.str(c.family_name);
        w.str(c.name_prefix); w.str(c.name_suffix); w.str(c.nickname); w.str(c.organization); w.str(c.job_title);
        w.u32(c.phones.length);
        c.phones.forEach(function (p) { w.str(p.label); w.str(p.number); });
        w.u32(c.emails.length);
        c.emails.forEach(function (e) { w.str(e.label); w.str(e.address); });
        w.u32(c.addresses.length);
        c.addresses.forEach(function (a) {
            w.str(a.label); w.str(a.street); w.str(a.city); w.str(a.region); w.str(a.postcode); w.str(a.country);
            w.str(a.formatted);
        });
        w.u32(c.urls.length);
        c.urls.forEach(function (u) { w.str(u); });
        w.str(c.birthday); w.str(c.note); w.bool(c.has_thumbnail); w.i32(c.thumbnail);
    }

    // Queues "call handle(payload)" then "release handle" (one-shot callbacks)
    function queueCall(handle, codec, writeFields, release) {
        var w = new Writer();
        w.u64(handle); w.u8(1);           // command 1: execute
        w.u8(T_ARRAY); w.u16(1);          // the argument list: one typed struct
        w.u8(T_TYPED_STRUCT); w.u32(codec);
        writeFields(w);
        state.packets.push(w.bytesOut());
        if (release !== false) {
            var r = new Writer();
            r.u64(handle); r.u8(2);       // command 2: release
            state.packets.push(r.bytesOut());
        }
    }

    function permResult(handle, error, message, permission) {
        queueCall(handle, C_PERMISSION_RESULT, function (w) {
            w.bool(error === OK); w.i32(error); w.str(message); w.i32(permission);
        });
        return error;
    }

    function contactsResult(handle, error, message, contacts) {
        queueCall(handle, C_RESULT, function (w) {
            w.bool(error === OK); w.i32(error); w.str(message); w.bool(error === CANCELLED);
            w.u32(contacts.length);
            contacts.forEach(function (c) { writeContact(w, c); });
            w.i32(contacts.length); w.i32(0); w.bool(false);
        });
        return error;
    }

    function imageResult(handle, error, message) {
        queueCall(handle, C_IMAGE_RESULT, function (w) {
            w.bool(error === OK); w.i32(error); w.str(message); w.i32(0); w.i32(0); w.i32(0);
        });
        return error;
    }

    function writeResult(handle, error, message, id) {
        queueCall(handle, C_WRITE_RESULT, function (w) {
            w.bool(error === OK); w.i32(error); w.str(message); w.str(id || "");
        });
        return error;
    }

    function unsupported(what) {
        return fail(UNSUPPORTED, what + " is not available in a browser (only contacts_pick, on Chrome for Android)");
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Picker
    // ---------------------------------------------------------------------------------------------------------------

    function pickerSupported() {
        return typeof navigator !== "undefined" && "contacts" in navigator && typeof window !== "undefined"
            && "ContactsManager" in window;
    }

    function emptyContact() {
        return { id: "", display_name: "", given_name: "", middle_name: "", family_name: "", name_prefix: "",
                 name_suffix: "", nickname: "", organization: "", job_title: "", phones: [], emails: [],
                 addresses: [], urls: [], birthday: "", note: "", has_thumbnail: false, thumbnail: 0 };
    }

    function iconToImage(blob) {
        if (typeof createImageBitmap !== "function") return Promise.resolve(0);
        return createImageBitmap(blob).then(function (bmp) {
            var cv = document.createElement("canvas");
            cv.width = bmp.width; cv.height = bmp.height;
            var ctx = cv.getContext("2d");
            ctx.drawImage(bmp, 0, 0);
            var data = ctx.getImageData(0, 0, bmp.width, bmp.height);
            var h = state.nextImage++;
            state.images[h] = { width: bmp.width, height: bmp.height, rgba: new Uint8Array(data.data.buffer.slice(0)) };
            if (bmp.close) bmp.close();
            return h;
        }).catch(function () { return 0; });
    }

    function convert(raw, fields) {
        var c = emptyContact();
        var names = raw.name || [];
        c.display_name = names.length ? String(names[0]) : "";
        if (fields & F_PHONES) c.phones = (raw.tel || []).map(function (t) { return { label: "other", number: String(t) }; });
        if (fields & F_EMAILS) c.emails = (raw.email || []).map(function (e) { return { label: "other", address: String(e) }; });
        if (fields & F_ADDRESSES) c.addresses = (raw.address || []).map(function (a) {
            var street = (a.addressLine || []).join(", ");
            var parts = [street, a.city, a.region, a.postalCode, a.country].filter(function (p) { return p; });
            return { label: "other", street: street, city: a.city || "", region: a.region || "",
                     postcode: a.postalCode || "", country: a.country || "", formatted: parts.join(", ") };
        });
        var icons = raw.icon || [];
        c.has_thumbnail = icons.length > 0;
        if (!(fields & F_THUMBNAIL) || !icons.length) return Promise.resolve(c);
        return iconToImage(icons[0]).then(function (h) { c.thumbnail = h; return c; });
    }

    function pick(handle, fields, multiple) {
        if ((fields & ~F_ALL) !== 0) return contactsResult(handle, fail(INVALID_ARGUMENT, "contacts_pick: fields must be ContactsField flags"), state.lastError, []);
        if (!pickerSupported()) return contactsResult(handle, fail(UNSUPPORTED, "This browser has no Contact Picker API (Chrome for Android has it)"), state.lastError, []);
        if (state.picking) return contactsResult(handle, fail(BUSY, "A contact picker is already open"), state.lastError, []);
        state.picking = true;
        var want = ["name"];
        if (fields & F_EMAILS) want.push("email");
        if (fields & F_PHONES) want.push("tel");
        if (fields & F_ADDRESSES) want.push("address");
        if (fields & F_THUMBNAIL) want.push("icon");
        var getProps = navigator.contacts.getProperties ? navigator.contacts.getProperties() : Promise.resolve(want);
        getProps.then(function (available) {
            var props = want.filter(function (p) { return available.indexOf(p) >= 0; });
            return navigator.contacts.select(props, { multiple: !!multiple });
        }).then(function (list) {
            if (!list || list.length === 0) {
                state.picking = false;
                contactsResult(handle, fail(CANCELLED, "The user closed the contact picker"), state.lastError, []);
                return;
            }
            return Promise.all(list.map(function (raw) { return convert(raw, fields); })).then(function (contacts) {
                state.picking = false;
                contactsResult(handle, OK, "", contacts);
            });
        }).catch(function (err) {
            state.picking = false;
            var name = err && err.name ? err.name : "";
            var msg = "contacts_pick failed: " + (err && err.message ? err.message : String(err));
            if (name === "SecurityError") msg = "contacts_pick must be called right after a tap or click (" + msg + ")";
            contactsResult(handle, fail(name === "InvalidStateError" ? BUSY : FAILED, msg), state.lastError, []);
        });
        return OK;
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Entry points (the externalName of every function in GMContacts.yy)
    // ---------------------------------------------------------------------------------------------------------------

    var api = {};

    api.__EXT_NATIVE__GMContacts_invocation_handler = function (ptr, len) {
        if (state.packets.length === 0) return 0;
        var ab = toArrayBuffer(ptr);
        if (ab === null) return 0;
        var count = Math.min(state.packets.length, 65535);
        var size = 3;
        for (var i = 0; i < count; i++) size += state.packets[i].length;
        if (size > ab.byteLength) return -size;   // ExtensionCore grows the buffer and calls again
        var bytes = new Uint8Array(ab), view = new DataView(ab);
        bytes[0] = T_ARRAY;
        view.setUint16(1, count, true);
        var o = 3;
        for (var j = 0; j < count; j++) { bytes.set(state.packets[j], o); o += state.packets[j].length; }
        state.packets.splice(0, count);
        return size;
    };

    api.__EXT_NATIVE__GMContacts_queue_buffer = function (ptr, len) {
        state.queuedBuffers.push({ ab: toArrayBuffer(ptr), size: len });
        return 0;
    };

    api.__EXT_NATIVE__contacts_get_version = function () { return VERSION; };
    api.__EXT_NATIVE__contacts_last_error = function () { return state.lastError; };
    api.__EXT_NATIVE__contacts_shutdown = function () {
        state.images = {};
        state.queuedBuffers = [];
        return 0;
    };
    api.__EXT_NATIVE__contacts_is_supported = function () { return 0; };
    api.__EXT_NATIVE__contacts_picker_is_supported = function () { return pickerSupported() ? 1 : 0; };
    api.__EXT_NATIVE__contacts_write_is_enabled = function () { return 0; };

    api.__EXT_NATIVE__contacts_get_permission = function (ptr, len) { return PERM_UNSUPPORTED; };

    api.__EXT_NATIVE__contacts_request_permission = function (ptr, len) {
        var r = new Reader(ptr); if (!r.ok) return FAILED;
        r.i32();
        return permResult(r.u64(), unsupported("Contacts permission"), state.lastError, PERM_UNSUPPORTED);
    };

    api.__EXT_NATIVE__contacts_manage_limited_access = function (ptr, len) {
        var r = new Reader(ptr); if (!r.ok) return FAILED;
        return permResult(r.u64(), unsupported("contacts_manage_limited_access"), state.lastError, PERM_UNSUPPORTED);
    };

    api.__EXT_NATIVE__contacts_open_settings = function () { return unsupported("contacts_open_settings"); };

    api.__EXT_NATIVE__contacts_pick = function (ptr, len) {
        var r = new Reader(ptr); if (!r.ok) return FAILED;
        var fields = r.i32(), multiple = r.bool(), handle = r.u64();
        return pick(handle, fields, multiple);
    };

    api.__EXT_NATIVE__contacts_query = function (ptr, len) {
        var r = new Reader(ptr); if (!r.ok) return FAILED;
        if (r.bool()) {                                  // ContactsQuery: 4 optional fields
            if (r.bool()) r.str();
            if (r.bool()) r.i32();
            if (r.bool()) r.i32();
            if (r.bool()) r.i32();
        }
        return contactsResult(r.u64(), unsupported("contacts_query"), state.lastError, []);
    };

    api.__EXT_NATIVE__contacts_get = function (ptr, len) {
        var r = new Reader(ptr); if (!r.ok) return FAILED;
        r.str(); r.i32();
        return contactsResult(r.u64(), unsupported("contacts_get"), state.lastError, []);
    };

    api.__EXT_NATIVE__contacts_get_thumbnail = function (ptr, len) {
        var r = new Reader(ptr); if (!r.ok) return FAILED;
        r.str(); r.bool();
        return imageResult(r.u64(), unsupported("contacts_get_thumbnail"), state.lastError);
    };

    api.__EXT_NATIVE__contacts_watch = function (ptr, len) {
        var r = new Reader(ptr); if (!r.ok) return FAILED;
        var handle = r.u64();
        var w = new Writer(); w.u64(handle); w.u8(2);    // never called: release it at once
        state.packets.push(w.bytesOut());
        return unsupported("contacts_watch");
    };

    api.__EXT_NATIVE__contacts_unwatch = function () { return unsupported("contacts_unwatch"); };

    function image(h) { return Object.prototype.hasOwnProperty.call(state.images, h) ? state.images[h] : null; }

    api.__EXT_NATIVE__contacts_image_width = function (h) {
        var img = image(h); return img ? img.width : fail(INVALID_HANDLE, "Unknown image handle " + h);
    };
    api.__EXT_NATIVE__contacts_image_height = function (h) {
        var img = image(h); return img ? img.height : fail(INVALID_HANDLE, "Unknown image handle " + h);
    };
    api.__EXT_NATIVE__contacts_image_read = function (ptr, len) {
        var target = state.queuedBuffers.shift();
        var r = new Reader(ptr); if (!r.ok) return FAILED;
        var h = r.i32(), offset = r.i32();
        var img = image(h);
        if (!img) return fail(INVALID_HANDLE, "Unknown image handle " + h);
        if (!target || !target.ab || offset < 0 || offset + img.rgba.length > target.ab.byteLength)
            return fail(INVALID_ARGUMENT, "contacts_image_read: the buffer needs " + img.rgba.length + " bytes from offset " + offset);
        new Uint8Array(target.ab).set(img.rgba, offset);
        return img.rgba.length;
    };
    api.__EXT_NATIVE__contacts_image_free = function (h) {
        if (!image(h)) return fail(INVALID_HANDLE, "Unknown image handle " + h);
        delete state.images[h];
        return OK;
    };

    // contacts_add / update / delete: skip the ContactsInput, answer Unsupported
    function skipInput(r) {
        var strs = 8;
        for (var i = 0; i < strs; i++) if (r.bool()) r.str();
        if (r.bool()) { var n = r.u32(); for (var a = 0; a < n; a++) { r.str(); r.str(); } }                // phones
        if (r.bool()) { var m = r.u32(); for (var b = 0; b < m; b++) { r.str(); r.str(); } }                // emails
        if (r.bool()) { var k = r.u32(); for (var c = 0; c < k; c++) { for (var f = 0; f < 7; f++) r.str(); } } // addresses
        if (r.bool()) { var u = r.u32(); for (var d = 0; d < u; d++) r.str(); }                             // urls
        if (r.bool()) r.str();   // birthday
        if (r.bool()) r.str();   // note
    }

    api.__EXT_NATIVE__contacts_add = function (ptr, len) {
        var r = new Reader(ptr); if (!r.ok) return FAILED;
        skipInput(r);
        return writeResult(r.u64(), unsupported("contacts_add"), state.lastError, "");
    };
    api.__EXT_NATIVE__contacts_update = function (ptr, len) {
        var r = new Reader(ptr); if (!r.ok) return FAILED;
        var id = r.str(); skipInput(r);
        return writeResult(r.u64(), unsupported("contacts_update"), state.lastError, id);
    };
    api.__EXT_NATIVE__contacts_delete = function (ptr, len) {
        var r = new Reader(ptr); if (!r.ok) return FAILED;
        var id = r.str();
        return writeResult(r.u64(), unsupported("contacts_delete"), state.lastError, id);
    };

    return api;
})();

// GameMaker calls extension functions by their externalName as globals
for (var __gmcontacts_name in GMContacts) {
    if (Object.prototype.hasOwnProperty.call(GMContacts, __gmcontacts_name)) window[__gmcontacts_name] = GMContacts[__gmcontacts_name];
}
