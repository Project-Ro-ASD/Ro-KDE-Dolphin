## 0013-dolphin-functional-app-name

- Upstream repository: https://invent.kde.org/system/dolphin.git
- Upstream base tag/commit: v26.12.0 (809b7b544e35e2dc7d28598eb46cd37616de1ec5), applied after 0001-0012
- Fedora 44 package version checked: dolphin-26.12.0-1.fc44
- Affected upstream files:
  - src/org.kde.dolphin.desktop (Name, Name[xx], Keywords)
  - src/org.kde.dolphin.appdata.xml (AppStream `<name>`)
  - src/main.cpp (KAboutData display name)
- Layer: application name only. File name of the .desktop entry, AppStream id, binary, D-Bus name, settings paths and the window title's folder part are unchanged.
- Reason (Ro-ASD): application naming v1 (Project-Ro-ASD/.github `docs/application-naming-v1-tr.md`): the user-visible name is the function, not the brand. Launcher, task bar, search and software store show "Files" (`Name=`) / "Dosyalar" (`Name[tr]=`). The KAboutData display name follows the same name through the ro-kde-dolphin domain, so the window title suffix, About and Quit texts match the launcher. "Dolphin" is appended to every `Keywords` line so searching for the old name still finds it.
- Other languages: upstream `Name[xx]` lines are all "Dolphin" (a brand, rarely translated) and AppStream `<name xml:lang>` likewise. They are removed instead of kept, so every other locale falls back to the English "Files" as the naming rule specifies; keeping them would show "Dolphin" in the launcher but "Files" in the window title. Translations for more languages are added here together with the ro-kde-dolphin catalog when Ro-ASD ships them.
- Override considered: a separate .desktop file under another name would create a second launcher entry and break the `org.kde.dolphin` application id (task bar grouping, default file manager, Meta+E). Patching the upstream entry keeps the id.
- Upstreamable: no, distribution-specific.
- Verification: patches 0001-0013 applied to v26.12.0; `desktop-file-validate` and `appstreamcli validate --no-net` pass on the patched files; `tests/check-patches.sh` checks the names and keywords.
- Upgrade risk: medium for rebase effort: the desktop and AppStream files carry upstream translations that change every release, so this patch usually needs to be regenerated (drop `Name[xx]` / `<name xml:lang>` lines, set the two names, append `Dolphin;` to `Keywords`).
