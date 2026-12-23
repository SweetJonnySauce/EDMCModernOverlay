# Release Notes

## 0.9.3

### Maintenance

- Added built-in overlay group definitions for EDMC-ExplorerLite Summary and Radar. [#276](https://github.com/SweetJonnySauce/EDMCModernOverlay/pull/276)

### Bug Fixes

- The Linux installer no longer tries to build the unused PyWayland package, which could cause Wayland installations to fail on Fedora 45 with Python 3.15. [#275](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/275)
- Fixed a delay of up to seven seconds when closing EDMC with clients still connected to the overlay server. [#271](https://github.com/SweetJonnySauce/EDMCModernOverlay/pull/271)
- If EDMC crashes or is forcibly closed, the overlay now exits after five failed attempts to reconnect. A quiet but connected overlay stays open. [#274](https://github.com/SweetJonnySauce/EDMCModernOverlay/pull/274)
- If the overlay repeatedly exits while EDMC is running, the watchdog now pauses and tries again automatically. It allows up to three launches per minute, and closing EDMC interrupts the wait. [#281](https://github.com/SweetJonnySauce/EDMCModernOverlay/pull/281)
- The Linux installer no longer mistakes an EDMC folder open in Dolphin or a script open in an editor for a running copy of EDMC. If it cannot check, it asks you to confirm that EDMC is closed. With `--assume-yes`, it warns you and continues. [#270](https://github.com/SweetJonnySauce/EDMCModernOverlay/pull/270)

### Documentation

- Clarified how long messages and shapes stay visible. A `ttl` of zero or less expires on the next cleanup cycle. To keep an item visible, use a positive `ttl` and resend it with the same `id` before it expires. This corrects the API documentation without changing runtime behavior. [#276](https://github.com/SweetJonnySauce/EDMCModernOverlay/pull/276)

## 0.9.2

### Features for Plugin Developers

- [`send_shape`](https://github.com/SweetJonnySauce/EDMCModernOverlay/wiki/send_shape-API) now supports circles. Set `shape="circle"`, use `x` and `y` for the center, and specify a positive `radius`. To keep concentric circles aligned as the overlay scales, put them in the same [plugin group](https://github.com/SweetJonnySauce/EDMCModernOverlay/wiki/define_plugin_group-API). Thanks to @dwomble for suggesting circles for [EDMC-ExplorerLite](https://github.com/dwomble/EDMC-ExplorerLite).
- Circles and rectangles now accept an optional `thickness` parameter for the outline. If your plugin uses circles or `thickness`, let users know they need EDMCModernOverlay 0.9.2 or later. Legacy EDMCOverlay and edmcoverlay2 do not support these features.

### Bug Fixes

- Reinstalling the overlay now preserves custom font preferences. [#259](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/259)

## 0.9.1

### Bug Fixes

- Fixed a Windows startup crash that prevented the Overlay Controller from opening in 0.9.0. [#241](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/241)

## 0.9.0

### Features
- Profiles! You can now create custom profiles and apply rules to them such as Ship, SRV, On Foot, etc. Each profile can have it's own overlay configuration. Supports Overlay Controller, hotkeys (requires [EDMCHotkeys](https://github.com/SweetJonnySauce/EDMCHotkeys) plugin), and chat commands. Addresses [#159](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/159) and [#180](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/180)
- Overlay Controller now has a background slider for opacity. This controls the alpha channel for background and background border colors. [#199](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/199) 

### Maintenance
- Set up @dwomble's test harness to do headless EDMC testing (copied from BGS-Tally). Fix [#207](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/207)

### Bug Fixes
- Fix [#183](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/183) - Enabled checkbox on Overlay Controller is confusing.
- Fix [#202](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/202) - Addressed issue where settings were not persisting across upgrades.

## 0.8.0

### Features
- Added per-plugin group on/off functionality. Available via Overlay Controller, chat commands, and [EDMCHotkey](github.com/SweetJonnySauce/EDMCHotkeys) actions.
- Added hotkey actions. Requires the newly released [EDMCHotkey](github.com/SweetJonnySauce/EDMCHotkeys) to be installed and configured.
- Added a dedicated `Controller` tab in plugin settings (positioned after `Overlay`).
- Added `Launch Controller` button as the first option on the `Controller` tab.

### Maintenance
- Added capability to Windows .exe installer to download python if 3.10+ is not available or accessible. 
- Plugin Developers: `define_plugin_group` now supports canonical API argument names alongside legacy compatibility aliases. Warning messages are logged once per plugin per legacy parameter used. See [[`define_plugin_group API`]](https://github.com/SweetJonnySauce/EDMCModernOverlay/wiki/define_plugin_group-API) wiki for more info. 
- Legacy alias usage emits a compatibility warning once per process per legacy argument per calling plugin.

- Settings button and hotkey launch paths now start the Overlay Controller immediately (no 3-second countdown).
- Moved grouping logic out of client and into separate module for use between both client and plugin

### Bug Fixes
- Fixed Overlay Controller group dropdown labeling so plugin-name prefixes are applied per group label (only when needed), instead of prefixing every group in the plugin collection.

## 0.7.7

### Features
  - New plugin groups added for Pioneer, Canonn, LandingPad, and EDR-Mining
  - Added a warning on startup if the opacity setting is less than 10% (90% transparent)
  - Added an experimental Windows-only "standalone mode" preference so the overlay can be selected as a separate app. This allows the overlay to work in [OBS](https://obsproject.com/) (A CMDR feature request) and potentially VR. See the [FAQ](https://github.com/SweetJonnySauce/EDMCModernOverlay/wiki/FAQs#does-edmcmodernoverlay-support-vr) for how to enable this feature.
  - Added `rpm-ostree` installer logic to support Bazzite Linux distro
  - Vector marker labels now accept `size` presets (`small`/`normal`/`large`/`huge`) via payload defaults or per-point overrides (defaults to `normal`). **Note to plugin developers:** This feature is not backwards compatible. 
  - Added [chat command argument](https://github.com/SweetJonnySauce/EDMCModernOverlay/wiki/Chat-Command) to set opacity via in-game chat
  - Added [chat command argument](https://github.com/SweetJonnySauce/EDMCModernOverlay/wiki/Chat-Command) to toggle overlay on / off. Default is `!ovr t` and is configurable in settings. Behind the scenes, all this does is set opacity of the overlay.
  - Added a "`test`" arguement to the chat launch command (`!ovr`) so `!ovr test` displays a test overlay for troubleshooting purposes.
  - Added [Getting Started](https://github.com/SweetJonnySauce/EDMCModernOverlay/wiki/Getting-Started) Wiki for Plugin developers and made the CMDR [Troubleshooting](https://github.com/SweetJonnySauce/EDMCModernOverlay/wiki/Troubleshooting) guide more user focused.
  - Added a Reset button to the Overlay Controller to reset the placement to plugin defaults. **Note to Plugin Developers**: When troubleshooting overlay issues with CMDRs, make sure to have them reset the placement to defaults to avoid a layering of multiple issues.
### Maintenance
  - Restructured settings to have an Experimental tab. This is done both for conservation of real estate and also allow for the concept of "non-cross platform" features (like standalone mode) being introduced.
  - Improved Overlay Controller error handling
  - Merged in [PR #145](https://github.com/SweetJonnySauce/EDMCModernOverlay/pull/145) to copy python rather than symlinking
  - Changed Bioscan Radar marker label position default to "below"
  - Added an undocumented argument to the chat command. `!ovr plugins` shows which plugins the CMDR has installed and if the overlay is enabled.
### Bug Fixes
  - Updates to payload tracing to help with Issue [#83](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/83) 
  - Changed client, controller, payload logs to UTC. Does not change the min version python3.10 contract.
  - Fixed [#101](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/101) where Overlay Controller preview boxes weren't respecting `controllerPreviewBoxMode="max"` settings
  - Fixed [#143](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/143) Align legacy TTL handling with EDMCOverlay: `ttl=0` expires immediately and callers must refresh periodically to keep payloads visible.
  - Fixed [#150](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/150) Set default marker label text size to 'normal' to match EDMCOverlay defaults
  - Changed Bioscan Radar marker label position default to "below"
  - Fixed test logo background. I had it at the CMDR setting level and not a the plugin level.

## 0.7.6
- Features
  - Added functionality to set plugin group background color via define_plugin_group for Plugin Authors or via Overlay Controller for CMDRs.
  - Added Font Step to preference pane and a Font preview button. This allows the CMDR to define the interval increase/decrease between the canonical font sizes "Small", "Normal", "Large", and "Huge". Addresses [#41](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/41)
  - Added a global payload opacity setting for CMDRs on the plugin preference pane. Reducing opacity makes all payloads semi-transparent on the game screen. Payloads that are already semi-transparent have their settings further reduced linearly with this setting. Adrsses [#33](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/33)
  - Moved a Dev only setting to "Keep overlay visible" to be always available on the preferences pane. Helpful when trying out other settings. (Fixes [#40](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/40))
- Plugin Developer Features
  - Added `markerLabelPosition` (`below`/`above`/`centered`) to `define_plugin_group` schema/API with default `below`.
  - Added `\n` and `\r\n` functionality to text payloads to support multiline text.
  - Provide a new option in `define_plugin_group` called `controller_preview_box_mode` (enum: `last` (default),`max`). This is used to determine how to size the orange border that shows up when the overlay controller is open. Some plugins send clear messages or slowly decay their on-screen HUDs so the border will shrink. By setting this property to `last` (default), it will use the last visible payload to determine the size of the orange border. By setting this property to `max`, it will use the largest visible payload seen to determine the size of the orange border. This now also includes a "Reset cached values" button on the pref pane to clear `overlay_group_cache.json` should it go astray.
- Bug Fixes
  - Fixes [#42](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/42) and [#43](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/43). Address nuanced backwards compatibility issues for vector images and marker labels that mainly affected EDR Navigation.
  - Fixed [#21](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/21). EDR Help and Docking payloads were not clearing when EDR sent the clear message. Modified the shim layer to allow positional arguments (see [#13](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/13))
  - Fixed [#46](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/46). Fedora install now checks to see if the `flatpak-spawn` package is installed. (Fedora packages it separately.)
  - Tweaked some preference settings for a more consistent UI/UX.
  - Fixed [#48](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/48). A "pinned" group in the overlay controller is when it's nudged up next to the edge. The arrow in the controller stays orange when pinned. This fix was to address a problem where pinning did not reset when the plugin group changed in the controller.
  - Fixed [#27](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/27). When a plugin sends a clear payload it's typically just ttl=0 , text="". This gets cached and the hud target in controller mode is misrepresented. Add capability to show the last visible (or max) payload size while in controller mode.
  - Cleaned up some inconsistencies with pref pane, internal messages being sent, and plugged `define_plugin_group` api into `utils/plugin_group_manager.py` for add/update operations.
  - Cleaned up a noisy log message (client connected)
  - Addresses [#56](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/56) by creating a vt_transparency.html asset you can download and view.
  - Fixed issue where updating README with latest VT source code report failed after locking down `main` from commits.
  - Fixed [#65](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/65) where `<space>` did not exit focus out of the controller id_prefix widget.
  - Fixed [#86](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/86) to have 100% on opacity sliders be on the left to match the UI/UX for what EDMC does already. 
  - Fixed [#80](https://github.com/SweetJonnySauce/EDMCModernOverlay/issues/80) where font bound settings could go out of control by adding enforcement rules and min/max boundaries.
  
## 0.7.5
- Features & Improvements:
  - EDMC 6.0.0 compatibility!
  - CMDR payload placements are now stored in `overlay_groupings.user.json` and are perserved across upgrades.
  - Diagnostics overhaul: EDMC’s DEBUG log level now drives every Modern Overlay logger, auto-creates `debug.json`, and exposes payload logging/stdout capture controls directly in the preferences panel while dev-only helpers live in the new `dev_settings.json`.
  - Overlay debug metrics now surface environment override inputs (applied, skipped, and values) to make override issues visible from the HUD.
  - Controller UI cleanup: preview now renders a single authoritative target box (no more dual “actual vs. target”), the absolute widget always mirrors controller coordinates without warning colors, and group pinning/anchor edits stay responsive.
- Bug Fixes
  - Fix #26. Give focus back to game after closing the controller on Windows
  - Fix #29 where fractional scaling caused overlay to span two monitors. See [Physical Clamping](https://github.com/SweetJonnySauce/EDMCModernOverlay/wiki/Physical_Clamping)
  - Center justification now uses origin-aware baselines (ignoring non-justified frames) to keep centered text inside its containing box; right justification is unchanged.
- Installer updates
  - A brand new EXE installer is now shipped with the release using Inno Setup.
  - Linux installer is compositor-aware: detects your compositor, can apply manifest-driven overrides (Qt scaling, force Xwayland when requested) via `--compositor auto|<id>|none`, and records accepted overrides in `overlay_client/env_overrides.json` without clobbering existing env vars.
  - Installers now ship a per-file `checksums.txt` manifest to validate the integrity of them before installation/upgrade.
  - Linux install: added Arch/pacman support alongside existing installers.
- Maintenance:
  - Overlay Controller⇄client targeting rewrite to address "jumping" of on-screen assets.
  - Cache + fallback hardening: while the controller is active we shorten cache flush debounces, immediately rewrite transformed bounds from the rendered geometry, and keep HUD fallback aligned even if the HUD momentarily drops payload frames.
  - Controller performance & usability: merged-group loader now feeds the controller UI, writes are isolated to the user config file, and reloads poll both shipped/user files with last-good fallback to keep editing responsive.
  - Made min-version of Python required 3.10 for Plugin, Client, and Controller.
  - Lifecycle hardening: centralized thread/timer management via a new lifecycle helper
  - Runtime delegation: moved broadcaster/watchdog orchestration and controller launch/termination into dedicated helpers, added hook-level smoke tests
- Known Issues
  - VirusTotal flags the EXE installer due to it being unsigned and/or because it builds its own Python environment. Build logs and scan details are provided on the link below.

## 0.7.4-dev
- Controller startup no longer crashes when Tk rejects a binding; unsupported or empty sequences are skipped with a warning instead.
- Default keyboard bindings drop the X11-only `<ISO_Left_Tab>` entry (Shift+Tab remains) to stay cross-platform.

## 0.7.2.4.1
- Fixed public API: `overlay_plugin.define_plugin_group` now accepts and persists `payload_justification`, matching the documented schema and UI tools. Third-party plugins can set justification without runtime errors.
