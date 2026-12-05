# Piper voices for names in other languages

Default and fallback stay **espeak-ng**. The welcome greeting is text only (no voice). This adds an optional neural voice for ONE other language, chosen at install time. Languages without a voice here stay on espeak-ng.

## What is here
- `mslm-piper-say.py`: our own small runner (python3, numpy, onnxruntime, libespeak-ng). It contains no code from the `piper-tts` pip package (GPL-3). It does load **libespeak-ng (GPL-3+)** at run time through ctypes for the phonemes, the same library the espeak-ng fallback already uses. **Flag for the project owner:** confirm he is fine with that (espeak-ng is already shipped for the fallback). Usage: `mslm-piper-say.py --lang fr --out /tmp/x.wav "Bon retour, the team"`. Exit code 0 only if a wav was written; any error (or 20 s without finishing) exits non-zero; the caller should still set its own timeout so the caller falls back to espeak-ng.
- `fetch-piper-voice.sh <lang> [outdir]`: build-time download of ONE voice with sha256 check (fails and writes nothing on a mismatch). Install the result to `/usr/share/mslm/voice/piper/<lang>/`. Only the chosen language is installed.
- `voices.json`: the six voices, their folder on Hugging Face, espeak voice name, byte size and sha256 of the model and its config.
- `tests/test_piper_say.py`: see Test status.

## The six voices
| Lang | Voice | Model size | Data license (from the voice MODEL_CARD) | Attribution needed |
|---|---|---|---|---|
| en | en_US-libritts_r-medium (904 speakers, always speaker 0; the voice .json files have no default-speaker key) | 79 MB | CC BY 4.0, LibriTTS-R (openslr.org/141) | **Yes** |
| fr | fr_FR-siwis-medium | 63 MB | CC BY 4.0, SIWIS (datashare.is.ed.ac.uk/handle/10283/2353) | **Yes** |
| es | es_ES-davefx-medium | 63 MB | CC0 | No |
| de | de_DE-kerstin-medium | 63 MB | CC0 | No |
| pt | pt_BR-faber-medium | 63 MB | CC0 | No |
| fa | fa_IR-ganji-medium | 64 MB | CC0 | No |

Licenses are read from each voice's MODEL_CARD at huggingface.co/rhasspy/piper-voices on 2026-11-27. They are the license of the training data as stated by the voice author. I did not audit the datasets themselves. The model weights are fetched from the Piper voices repo, not stored in our repo.

### Attribution text (MUST ship in the ISO when en or fr is installed. `fetch-piper-voice.sh` writes it to `<outdir>/<lang>/ATTRIBUTION.txt` for en and fr; install it with the voice and to /usr/share/doc/mslm/voices.txt, and show it on the About page)
- English voice: trained on LibriTTS-R (Koizumi et al., 2023), CC BY 4.0, https://www.openslr.org/141/ . Piper voice "libritts_r" by the Rhasspy / Open Home Foundation project. Changes: fine-tuned and converted to ONNX by the Piper authors.
- French voice: trained on the SIWIS French Speech Synthesis Database (University of Edinburgh), CC BY 4.0, https://datashare.is.ed.ac.uk/handle/10283/2353 . Piper voice "siwis". Changes: fine-tuned and converted to ONNX by the Piper authors.
The CC0 voices need no credit.

## Size and RAM
- One model: 63 to 79 MB on disk. RAM: not measured for our runner (the demo used the piper package, and I do not have its peak figure written down). Expect a few hundred MB while speaking. It speaks once at login, then exits. NOT MEASURED.
- Runtime packages: onnxruntime-cpu and numpy come with the Piper voice (about 140 MB together). Sizes exclude their dependencies.
- Nothing is in the repo; only the chosen voice is installed at build time.

## How it plugs in
Not wired into the Welcome back screen yet. That change belongs to PR #23. The caller should: pick the voice by the language chosen at install; run `mslm-piper-say.py`; if it exits non-zero, run the existing espeak-ng path. It speaks the name (the greeting text for that language is the caller's job).

## Test status
- Done here (no espeak-ng binary in my sandbox): `tests/test_piper_say.py` replaces our phonemizer with Piper's own espeak bridge (test only) and checks, for all six voices: phoneme ids are identical to Piper's; the model runs through our runner and returns audio of a sensible length; the sha256 pins match the downloaded files; a missing model exits non-zero without a wav. All pass.
- NOT TESTED: our own libespeak-ng phonemizer path (needs the espeak-ng library), `fetch-piper-voice.sh` end to end, running on the ISO, and how it sounds. I cannot listen to audio; someone has to judge by ear.
- Known difference: our phonemizer returns clause phonemes without the punctuation marks Piper keeps, so very long sentences may sound slightly flatter. Names and short phrases are fine.
