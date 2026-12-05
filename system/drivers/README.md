# Drivers and Wi-Fi out of the box (plan + prototype)

## ISO package set (small, no extra RAM cost)
- `linux-firmware` (covers Intel, Atheros, MediaTek, most Realtek, AMD GPU firmware). Big (hundreds of MB unpacked), but it is what makes Wi-Fi work on most laptops. Exact ISO size impact: measure at the first build.
- `networkmanager` + `plasma-nm` (KDE tray), `iwd` optional backend, `wireless-regdb`, `bluez` + `bluez-utils`.
- GPU: `mesa`, `vulkan-radeon`, `vulkan-intel`. NVIDIA: offer `nvidia-open` in the installer's driver step (not by default: large and kernel-bound).
- `sof-firmware` for modern Intel laptop audio. `intel-ucode`, `amd-ucode`.
- Not in the ISO: `broadcom-wl` (proprietary blob; only if the user chooses it, and Settings must say it is proprietary).

## `mslm-hwcheck`
Read-only script. Prints one JSON object per line: GPU, driver hint, Wi-Fi hardware, NetworkManager state, rfkill, firmware load errors from dmesg. Settings and the welcome app can show "Your Wi-Fi: ready / needs a driver".

## Status: NOT TESTED on real hardware. Syntax checked only. Package names need verifying against the current Arch repos when the build starts.
Everything here is original and CC0.
