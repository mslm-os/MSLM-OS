# winapp-suggest (DRAFT, NOT TESTED in a VM)
Install: script -> /usr/lib/mslm/, json -> /usr/share/mslm/winapps.json, .desktop -> /usr/share/applications/, then `update-desktop-database` and set default: `xdg-mime default mslm-winapp-suggest.desktop application/x-ms-dos-executable application/vnd.microsoft.portable-executable application/x-msi`.
Zorin does the same idea with 240+ apps (https://blog.zorin.com/2026/04/15/zorin-os-18.1-is-released/). Ours is 6 entries, to be extended.
Offline only. It never runs the .exe.
Install the script with `install -m755 mslm-winapp-suggest /usr/lib/mslm/` (the web editor used for this draft cannot set the executable bit, so the file in git may be mode 644 until someone runs `git update-index --chmod=+x`).
Matching (3 Dec 2026): each `match` entry in winapps.json is a regular expression tested against the lower-cased file name only (not the folder), anchored at the start. `ChromeSetup.exe` matches Chrome, `chrome-driver-setup.exe` does not; `OfficeSetup.exe` matches Office, `office-hours-notes.exe` does not.
Alternatives: entries with a `flatpak` id point to the store (ids checked against installer/apps/flatpak-apps.json). Firefox, Kate and Ark are system packages in iso/packages/packages.txt, not Flatpaks, so those entries use `system` and say the app is already installed.
Open items: MIME names UNKNOWN on Arch (check with `xdg-mime query filetype`), Arabic dialog rendering via kdialog NOT TESTED on Arch/KDE (the matching and message text were run in a plain shell only), whether Wine is ever added is the project owner's decision.
