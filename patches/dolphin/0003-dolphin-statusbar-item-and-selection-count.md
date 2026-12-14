## 0003-dolphin-statusbar-item-and-selection-count

- Upstream repository: https://invent.kde.org/system/dolphin.git
- Upstream base tag/commit: v26.12.0 (809b7b544e35e2dc7d28598eb46cd37616de1ec5), applied after 0001 and 0002
- Fedora 44 package version checked: dolphin-26.12.0-1.fc44
- Affected upstream files:
  - src/views/dolphinview.cpp (DolphinView::requestStatusBarText)
  - src/dolphinviewcontainer.cpp (DolphinViewContainer::showItemInfo)
- Layer: UI only. Changes the status bar text. The recursive size stat job for the status text is no longer started; no file operation or admin logic is touched.
- Reason (Ro-ASD): the design shows "12 öğe, 1 seçili" (visible items incl. expanded folders, selection count) and no per-item text on hover.
- Translations: new strings use the Ro-ASD translation domain "ro-kde-dolphin" (i18ndp), not Dolphin's own catalog. Turkish is in overrides/translations/ro-kde-dolphin.po; the compiled .mo must be installed as /usr/share/locale/tr/LC_MESSAGES/ro-kde-dolphin.mo by packaging.
- Override considered: yes. Existing Dolphin strings combine into "12 öge, 1 öge seçildi", which does not match the design.
- Upstreamable: no, design-specific.
- Verification: built against v26.08.1 + 0001 + 0002, tr locale, .mo in ~/.local/share/locale; shows "5 öğe" without selection, "5 öğe, 1 seçili" with selection, unchanged while hovering.
- Upgrade risk: medium. requestStatusBarText and showItemInfo are touched; re-check both on the next Dolphin release.
- Rebase 2026-12-15 (v26.08.1 → v26.12.0): upstream showItemInfo now stats the hovered item with a KIO::StatJob (m_hoveredItemStatJob) and requestStatusBarText uses activeSelectionManager(). The patch keeps killing a pending hover stat job, never starts a new one, and reads the selection from activeSelectionManager(). The two upstream helpers hasStatusBarInfoCached/itemWithStatResult stay in place, marked [[maybe_unused]].
