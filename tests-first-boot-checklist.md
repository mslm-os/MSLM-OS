# MSLM OS first-boot manual test checklist

Short list for the first start of a fresh install. Tick each line. Write what you saw if it differs.

Tester: ______  Date: ______  ISO / build: ______  Machine or VM: ______

## 1. Boot and login
- [ ] Power on. The boot menu shows MSLM OS. **Expected:** menu appears, MSLM OS is the first entry.
- [ ] Boot splash. **Expected:** MSLM logo and a thin progress bar, no text errors.
- [ ] Login screen. **Expected:** MSLM logo, your user name, password field.
- [ ] Wrong password. **Expected:** a clear error, the field clears, no crash.
- [ ] Right password. **Expected:** desktop opens in under 30 seconds; "Welcome back, <name>" shows for about 3 seconds.

## 2. Settings
- [ ] Open Settings from the menu. **Expected:** window opens, categories listed on the side.
- [ ] Open 3 categories (Appearance, Sound, Network). **Expected:** each page opens with no empty or broken page.
- [ ] Search for "sound" in Settings search. **Expected:** matching items appear and open on Enter.
- [ ] A setting that is not built yet. **Expected:** greyed out and marked "Coming later", not clickable.

## 3. Theme switch
- [ ] Switch White to Black in Appearance. **Expected:** windows, top bar and menu change at once, text stays readable.
- [ ] Switch back to White. **Expected:** same, no leftover dark parts.
- [ ] Log out and in. **Expected:** the chosen theme is still active.

## 4. Arabic and RTL
- [ ] Set the language to Arabic. **Expected:** menu and Settings switch to Arabic, layout mirrors (sidebar and menu on the right).
- [ ] Look at Arabic text in 3 apps. **Expected:** letters joined, no boxes, no cut-off text.
- [ ] Type Arabic in a text field. **Expected:** text goes right to left, cursor behaves.
- [ ] Switch back to English. **Expected:** layout returns to left to right.

## 5. Network
- [ ] Open the network icon in the top bar. **Expected:** list of Wi-Fi networks.
- [ ] Connect to a Wi-Fi network (or plug in a cable). **Expected:** shows "Connected" within 15 seconds.
- [ ] Open the browser and load any website. **Expected:** page loads.
- [ ] Turn Wi-Fi off and on. **Expected:** icon updates, it reconnects by itself.

## 6. Sound
- [ ] Startup sound. **Expected:** a soft sound at login (if system sounds are on).
- [ ] Play a sound or video. **Expected:** you hear it, no crackle.
- [ ] Move the volume slider in the top bar. **Expected:** volume changes and the level shows.
- [ ] Mute and unmute. **Expected:** sound stops and returns, icon changes.

## Result
- [ ] All lines passed
- [ ] Problems found (list line numbers and what happened): ______________________
