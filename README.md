# OneForAll Companion for EllesmereUI

Give OneForAll a header, tabs and window border that follow your EllesmereUI theme. Jump straight from EllesmereUI settings to the OneForAll page you need.

**An unofficial plugin for WoW Forever by SkylarKelty.** Requires [EllesmereUI](https://www.curseforge.com/wow/addons/ellesmereui) by Ellesmere and [OneForAll](https://www.curseforge.com/wow/addons/oneforall-forever) by Smoergi. Keep both enabled.

## Choose what to style

Turn each part of the theme on or off independently.

- **Window header** shows the current section in Fira Sans with your EllesmereUI accent colour.
- **Tab accents** underline the open page. Hovering over another tab leaves the selection in place.
- **Window border** adds a thin frame in your accent colour.

The pages inside the window retain OneForAll's own layout and styling. Your appearance choices are saved across the account.

## Getting started

1. Enable **Blizzard Skins+** in the EllesmereUI suite for the visual theme.
2. Under **Blizzard Skins+ → Window Skins → Third-Party Addons**, make sure third-party skinning is enabled for **OneForAll Companion for EllesmereUI**.
3. Type `/euiofa` or open **EllesmereUI → Interface Extensions → OneForAll** to customise the window or open a shortcut. You can also change the same appearance settings from **OneForAll → 3rd party plugins → EllesmereUI Companion**.

Shortcuts open Armory, Dungeons & Raids, Professions, Talent Trees, Library Books, Hunter Pets, Quality of Life and Settings. They work even if you leave the visual theme off.

## Installation

For manual installation, place the `OneForAllCompanionForEllesmereUI` folder in `_forever_/Interface/AddOns/` and restart WoW. The file `OneForAllCompanionForEllesmereUI.toc` belongs directly inside that folder.

### Upgrading from the early build

If you used `EllesmereUIOneForAll`, close WoW and back up your settings. Move the old addon folder out of AddOns before installing the new folder. To retain your settings, copy `EllesmereUIOneForAll.lua` to `OneForAllCompanionForEllesmereUI.lua` in the account SavedVariables folder under `_forever_/WTF/Account/`. Keep any existing new file. Enable third-party skinning for the new plugin name if needed.

## Support and credits

[Report an issue](https://github.com/SkylarKelty/EllesmereUIOneForAll/issues) with the addon version, WoW build and steps to reproduce the problem. This independent plugin is available under the MIT License. EllesmereUI and OneForAll are separate projects and retain their own licences.
