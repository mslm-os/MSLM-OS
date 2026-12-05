# Arabic translation for the Calamares branding (slideshow sentence)

Calamares loads branding translations from `<branding folder>/lang/calamares-<componentName>_<locale>.qm` (checked in Calamares `Branding.cpp`, `src/branding/README.md`). componentName is `mslm` or `mslm-white` (from branding.desc).

This PR adds only the source files `lang/calamares-mslm_ar.ts` and `lang/calamares-mslm-white_ar.ts`, with the one sentence in show.qml: "Installing MSLM OS. This takes a few minutes." = "جارٍ تثبيت MSLM OS. يستغرق ذلك بضع دقائق." (approved by the team). It does not touch the files of PR #29.

Needed from the build (not done here, no Qt tools in my environment): compile each `.ts` to `.qm` with `lrelease calamares-mslm_ar.ts` (Qt linguist tools) and install both into the `lang/` folder next to show.qml. Version text: use "0.1 (preview)" on English and "0.1 (نسخة تجريبية)" on Arabic (the team approved both). branding.desc strings are NOT translated by Calamares (its own README says so), so the Arabic version text needs a different route (for example two branding versions, or leave it). That is a decision for Azure/the build team.
NOT TESTED in Calamares. The `.ts` context name `show` (the QML file name) is the usual rule for qsTr in QML, but I did not confirm it against a running Calamares.

## Build requirement
The ISO build must run `lrelease` (package `qt6-tools`, now in iso/packages/packages.txt) on each `.ts` file to make the `.qm` that Calamares loads. Without that step the Arabic text silently does not show and the installer falls back to English. Check that `lang/calamares-mslm_ar.qm` exists in the built branding folder.
