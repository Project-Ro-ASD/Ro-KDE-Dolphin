## 0012-dolphin-context-menu-quick-row-more-options

- Upstream repository: https://invent.kde.org/system/dolphin.git
- Upstream base tag/commit: v26.12.0 (809b7b544e35e2dc7d28598eb46cd37616de1ec5), applied after 0001-0011
- Fedora 44 package version checked: dolphin-26.12.0-1.fc44
- Affected upstream files:
  - src/dolphincontextmenu.cpp (item and viewport context menus; trash menus unchanged)
  - src/dolphincontextmenu.h (two helpers take a target menu; one new private helper)
- Layer: menu layout only. Every entry is an existing Dolphin, KIO or plugin action, triggered exactly as before. No KIO, file operation or admin logic is touched; nothing is removed.
- Reason (Ro-ASD): design "B" chosen on 2026-10-21 (Ro-KDE-Dolphin context menu mockups):
  - Item menu (files, folders, multiple selection): a row of four large buttons on top (Cut, Copy, Rename, Move to Trash, or Delete / the Shift-aware remove action exactly as upstream chooses), then the open group (new tab, new window, split view, open with), then Create New, Copy Location, Paste, Duplicate Here, Add to Places (and Delete when both trash and delete are shown), Copy To / Move To when enabled, then "More Options" (plugins: actions, activities, tags, compress, open as administrator; open terminal for folders; version control), then Properties.
  - Empty area menu: buttons for New Folder, Paste (disabled when there is nothing to paste), Terminal (only where upstream offers it) and Hidden Files (toggle), then Create New, View Mode, Sort By, then "More Options" (open with, Add to Places, plugins, version control), then Properties. The terminal action is still handed to KFileItemActions here, as upstream does, so service menus stay grouped under "Actions" (with three or fewer entries KIO would otherwise list them loose).
- The buttons mirror their actions (icon, enabled and checked state, shortcut in the tooltip) and close the menu before triggering. The Terminal button asks for `utilities-terminal-symbolic` (falls back to the terminal app's icon), so the row stays monochrome. The button tile is the window color mixed with 10 % text, painted over the translucent menu at 40 % own opacity (opaque tile when the Breeze `MenuOpacity` is 95 or more; read from `breezerc`, once per process). The tile layer sits on top of the menu layer, so their opacities add up: tile area opacity = 1 - (1 - menu) x (1 - 0.4), e.g. 76 % over a 60 % menu. An earlier rule "tile = menu + 5 points" made the tile area 86 % opaque at menu 60 and looked opaque; a fixed 40 % keeps the tile area clearly less see-through than the menu without hiding the glass. The tile is a little lighter than the menu and never black, and it follows any color scheme, with a 12 px corner radius and no extra side margin in the row: the Ro menu frame is 16 px, the gap to the items 4 px, so the tiles, the selected row and the focus outline (12 px, Ro-Style) are concentric with it. "More Options" is only added when it has entries, and gets two lines of extra width so submenu labels do not run into their arrows.
- Strings: short button labels and "More Options" in the ro-kde-dolphin domain (overrides/translations).
- Override considered: yes. Dolphin's context menu settings can only hide some entries; grouping and the button row need code.
- Upstreamable: no, design-specific.
- Verification: patch series applies to v26.08.1; build and menus checked with the release workflow dry run and on Fedora 44.
- Upgrade risk: medium. dolphincontextmenu.cpp changes often upstream; re-check addItemContextMenu, addViewportContextMenu, insertDefaultItemActions and addAdditionalActions on every rebase.
- Rebase 2026-12-15 (v26.08.1 → v26.12.0): only the include block context changed in src/dolphincontextmenu.cpp; the patch body is unchanged.
