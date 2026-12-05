# MSLM OS: release steps (draft)

Status: draft. Nothing here was run on a real release. NOT TESTED. Items marked OPEN need a decision from the project owner.

## Before publishing an ISO
1. Run `docs/TEST-CHECKLIST.md` on a 2 GB and a 4 GB VM. A release needs every line passed or noted.
2. Run `tests/post_install_check.sh` in the installed VM. Every check must pass. SKIP is not a pass.
3. Run `python3 tests/check_modules.py` and `bash iso/packages/check-packages.sh` (package names against archlinux.org).
4. Name the ISO with a version and date, for example `mslm-os-0.1-2026-11-28-x86_64.iso`.

## Files to publish next to every ISO
| File | How | Why |
|---|---|---|
| `<iso>.sha256` | `sha256sum <iso> > <iso>.sha256` | Lets anyone check the download is whole. |
| Signature (not in v0.1) | Decision of Nov 28: SHA256 only for now. GPG signing comes later, with an offline key, once a named person holds it. Never put a private key in any repo. | The checksum shows the file is whole, not who made it. Say so on the download page. |
| `packages-<version>.txt` | The full list of installed packages with versions, taken from the ISO build (`pacman -Q` inside the image). | Needed for the source offer and for finding what shipped. |
| `SOURCE-OFFER.md` | From `docs/SOURCE-OFFER.md` with the real source location filled in (OPEN). | Licence duty for GPL software. |
| `CREDITS` | The About / credits page content. | Attribution duties (Tanzil, adhan, GeoNames, Hisn data, Piper voices if shipped). |

Tell users how to check: `sha256sum -c <iso>.sha256`. Post the same SHA256 in the release notes too (a second place).

## Honest wording
Credit line: "based on Arch Linux and KDE Plasma". Do not say "official", "endorsed" or "certified" about Arch or KDE. Do not use the Arch or KDE logos as MSLM branding.

## Held items that must be decided before a public release
- espeak-ng and Piper voices (GPL source offer, voice model rights): see PR #42.
- Adhan audio is CC BY-SA 4.0: credit and the same licence for the audio file.
- Piper en and fr voices are CC BY 4.0: credit needed if shipped.
- Encryption (LUKS) is off until it has the right initramfs hook and a VM boot test.
- Licence of the project's own files: MIT (decision of Nov 28). Third-party material keeps its own licence. Files that still carry an `Original, CC0.` header are being changed to MIT.
