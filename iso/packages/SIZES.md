# Size table (DRAFT). Source: archlinux.org package JSON, read 29 Nov 2026.
"Installed" = the package alone, MiB. Dependencies already in the ISO are free, new ones add more (NOT computed). Real ISO delta is UNKNOWN until built.

| package | installed MiB | download MiB | direct deps | version | placement |
|---|---|---|---|---|---|
| okular | 19.6 | 7.1 | 34 | 26.08.3 | optional |
| gwenview | 11.5 | 6.6 | 38 | 26.08.3 | optional |
| cups | 12.8 | 5.2 | 14 | 2.4.20 | BASE (proposed) |
| cups-pdf | 0.2 | 0.0 | 4 | 3.0.3 | optional |
| system-config-printer | 8.2 | 1.2 | 14 | 1.5.18 | optional |
| print-manager | 3.0 | 0.6 | 19 | 6.8.3 | BASE (proposed) |
| sane | 18.7 | 3.8 | 31 | 1.4.0 | optional |
| skanlite | 3.0 | 2.4 | 12 | 26.08.3 | optional |
| fwupd | 19.2 | 8.8 | 32 | 2.1.10 | BASE (proposed) |
| bluedevil | 2.7 | 0.7 | 20 | 6.8.3 | optional |
| elisa | 7.0 | 2.0 | 23 | 26.08.3 | optional |
| kup | 2.6 | 0.5 | 24 | 6.8.3 | optional |
| filelight | 1.5 | 0.8 | 13 | 26.08.3 | optional |
| kcalc | 3.0 | 0.7 | 17 | 26.08.3 | optional |
| plasma-systemmonitor | 3.0 | 0.6 | 23 | 6.8.3 | optional |
| kdeconnect | 7.2 | 1.5 | 37 | 26.08.3 | decision / not drafted |
| libreoffice-fresh | 424.5 | 148.6 | 75 | 26.8.3 | decision / not drafted |
| wine | 592.9 | 77.3 | 19 | 11.23 | decision / not drafted |
| plasma-firewall | 1.4 | 0.5 | 10 | 6.8.3 | decision / not drafted |
| linux-lts | 156.1 | 155.7 | 3 | 6.18.65 | decision / not drafted |
| apparmor | 4.9 | 1.3 | 7 | 4.1.8 | decision / not drafted |
| haruna | 6.8 | 1.4 | 22 | 1.9.1 | decision / not drafted |

Proposed base total (package-only): cups 12.8 + print-manager 3.0 + fwupd 19.2 = about 35 MiB installed, before new dependencies (KDE frameworks are mostly present with Plasma). okular (19.6) and gwenview (11.5) are optional, not base. Download for the three base packages: 5.2 + 0.6 + 8.8 = about 14.6 MiB.
Services: cups.socket (on-demand), fwupd is D-Bus activated. Nothing runs always-on. RAM impact on 2 GB machines UNKNOWN, NOT TESTED.
Flatpak alternatives: LibreOffice is 424.5 MiB as an Arch package (150 MiB download) or the 804 MB Flatpak already in the catalog, keep it optional.
