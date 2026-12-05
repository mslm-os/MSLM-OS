# MSLM OS: first release test checklist

Mark each line: pass, fail (write a short note), or skipped. Write the date, the ISO build name, and who tested.

Build: ____________  Date: ________  Tester: ________

## 1. Install on a VM

Run the whole list once on each VM.

| Item | 2 GB RAM VM | 4 GB RAM VM |
| --- | --- | --- |
| ISO boots to the live session | | |
| Installer opens in Arabic and text is not cut off | | |
| Disk step works (use the whole disk) | | |
| Install finishes with no error | | |
| Reboot into the installed system | | |
| Arabic and English keyboard layouts both work | | |
| Idle RAM use after login (write the number) | | |
| System feels usable after 10 minutes (no freezing) | | |
| Shutdown and restart work | | |

VM settings to write down: CPU cores, disk size, UEFI or BIOS, hypervisor.

## 2. First boot and welcome app

- [ ] Welcome app opens on its own at first login
- [ ] Arabic and English both show, with correct direction (RTL / LTR)
- [ ] Country list works. Picking a country sets the first time zone of that country
- [ ] Time zone change takes effect right away (check the clock)
- [ ] Language change shows "Log out now". After log in the new language shows
- [ ] Wrong or cancelled password prompt shows a clear message and nothing breaks
- [ ] Theme picker: green and gold, violet. The choice stays after reopening
- [ ] About and credits panel opens and the links are readable
- [ ] The credit line says the system is based on Arch Linux and KDE Plasma
- [ ] Get started closes the app and it does not open again at the next login

## 3. Each module

Prayer times
- [ ] Opens, shows 5 prayers plus sunrise for the chosen city
- [ ] Country from the welcome app is used as the default
- [ ] Changing city updates the times
- [ ] Adhan plays and stops
- [ ] Times match a trusted source for 2 cities (write which)

Qibla
- [ ] Opens, shows a direction for the chosen city
- [ ] Direction looks right for Cairo (about 136 degrees from north)

Adhkar
- [ ] Morning, evening, after prayer, sleep lists open
- [ ] Counters work and reset
- [ ] Reference line shows under each card
- [ ] Caution note shows for the disputed hadith

Quran
- [ ] Opens, all 114 surahs listed
- [ ] Open the first, a middle and the last surah, text is not broken
- [ ] The Tanzil credit and link are visible
- [ ] Search or jump works (if present)

## 4. App store

- [ ] Store opens with the curated list
- [ ] Install one small app (needs internet), it shows in the menu and opens
- [ ] Remove that app

## 5. Offline behaviour

Disconnect the network (turn off the VM network adapter), then restart the system.

- [ ] System boots and logs in
- [ ] All four modules open and work
- [ ] The welcome app works. Setting the time zone still works
- [ ] No module shows a blank page or a network error
- [ ] No request to an outside address (check with a network monitor if possible)
- [ ] Store shows a clear message that it needs internet

## 6. Look and rules

- [ ] Glass look is consistent, no blue accent anywhere in the modules
- [ ] Fonts load offline and Arabic text is clear
- [ ] No other Arch branding anywhere

## 7. Result

- [ ] Blocking problems found: ____
- [ ] OK to release: yes / no
