# Testing GMContacts

The demo has a build configuration **Autotest** (`#macro Autotest:GC_AUTOTEST_BUILD true`). In that configuration
the game runs `scr_gc_autotest` at start and writes `<save folder>/gmcontacts_autotest_log.txt`, which ends with
`RESULT: N passed, M failed` and `AUTOTEST DONE`. Desktop builds quit when done; phones keep the results on the
**Tests** tab.

## Safety

The full test adds, edits and deletes contacts. It therefore:

- runs only on an **Android emulator** (os_get_info shows sdk_gphone / emulator / ranchu / goldfish / generic) or the
  **iOS simulator** (`SIMULATOR_DEVICE_NAME` is set). On a real device it logs `REFUSED` and does nothing else;
- touches only contacts it creates itself (given names Ada, Bob, Cy, family name `Zz<run tag>`), and deletes them in
  their own steps even when a check failed;
- on macOS runs only the "no data" checks (it never reads or writes the Mac's address book);
- on Windows, Linux and the web runs the "unsupported" checks (every call returns Unsupported and calls back once).

The runner grants the permission first, so no dialog waits for a tap:

- Android: `adb shell pm grant com.kaguva.gmcontacts android.permission.READ_CONTACTS` (and `WRITE_CONTACTS`)
- iOS simulator: `xcrun simctl privacy <udid> grant contacts com.kaguva.gmcontacts`

## What the full test checks (emulator / simulator)

Permission status, bad arguments (limit 0 / 501, malformed birthday: nothing added), add 3 contacts (names, phones,
e-mails, address, organization, job title, birthday `--07-04`, URL), search by family name / phone number / e-mail,
name sort order, paging (limit 2: total, has_more, offsets), Default fields leaving addresses out, get with all
fields, thumbnail of a contact without a photo (success, image 0), update (changed fields replaced, others kept,
display name recomputed), watch events after writes, delete each, `NotFound` after delete, and no fake contact left.

Not covered by the autotest: decoding a real photo (contacts_add takes no image), the system picker (it needs a tap),
the permission dialog itself and iOS limited access (both need a person).

## Scripts

| Platform | Command | Where |
|---|---|---|
| Windows | `powershell -ExecutionPolicy Bypass -File tools\windows\gc_build.ps1` (DLL), then `tools\windows\gc_task.ps1` (Igor + run in the desktop session) | Windows PC |
| macOS | `bash tools/mac/gc_run_mac.sh` (dylib + Igor + YoYo Runner) | Mac mini |
| iOS simulator | `bash tools/mac/gc_ios_sim.sh` (xcframework + Igor `ios Package` + xcodebuild for the simulator, own simulator `gmcontacts_autotest_sim`) | Mac mini |
| Android | `powershell -ExecutionPolicy Bypass -File tools\build_android.ps1 -Config Autotest`, then on an **emulator** only: `scp <apk> macmini:emu/apk/` and `ssh macmini 'bash ~/tools/emu_run.sh ~/emu/apk/<apk> 120 60 </dev/null'` (installs with the permissions granted, prints the autotest lines, removes the app) | laptop (build), Mac mini (Android 15 emulator) |
| HTML5 | GameNetworkingSockets' `tools/html5_check` (Igor `HTML5 zip`, headless Edge) | laptop |

Traps met while making these:

- Android's `Phone.CONTENT_FILTER_URI` only matches from the start of the stored number: for "+15550301234" it answers
  "+1555030" but not "5550301234", "15550301234" or "1234" (checked on Android 15). GMContacts.java adds a pass over the
  phone rows that compares digits only; the "search by phone" steps check it.
- Xcode 27 builds iOS 15 and later only: the demo's minimum is 15.0 and the library is built for 15.0.
- Igor's `ios Package` on the Mac leaves the Xcode project's `Fw/` folder empty; unzip
  `iOSSourceFromMac/GMContacts.zip` into it before `xcodebuild`.
- Igor's Android release build stops at Gradle without a keystore ("path may not be null"); `build_android.ps1` signs
  with the debug key instead.
- `os_type` reports Windows inside a browser: the desktop `game_end()` checks `os_browser` first.
- HTML5, three extgen bugs (details: D:\Github\GMRtMidi\docs\EXTGEN_BUGS.md):
  1. every callback got handle 0, so with two callbacks alive both results went to the first one. Fixed by
     GMRtMidi's `tools/patch_extcore_web.pl` on ExtensionCore_api.gml (re-run after every extgen run); the common
     step "two callbacks at once" checks it on every platform.
  2. an extension function passed as a value compiles to undefined ("unable to call function undefined");
  3. strings written by the JS read as "" (HTML5's buffer_read(buffer_string) stops at the used size).
  2 and 3 are fixed at game start by the script `GMContacts_web`; its wrapper sets the used size before every dispatch.
- iOS 27 simulator: GameMaker 2024.14's iOS runner (no UIScene life cycle) built with the iOS 27 SDK is refused at
  launch ("Application failed to launch: UIScene life cycle is required"). The app builds and installs; running the
  full iOS test needs an iOS 26 (or older) simulator runtime, where this is only a warning, or a newer GameMaker runtime.
