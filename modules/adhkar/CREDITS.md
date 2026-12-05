# Adhkar credits

- Texts: Hisn al-Muslim (Fortress of the Muslim) by Sheikh Sa'id bin Ali bin Wahf al-Qahtani.
- Data file: assets/adhkar.js is built from https://github.com/asellam/HisnElMuslim (file hisn.json), MIT License, Copyright (c) 2021 Abdellah SELLAM. The author typed the adhkar from the printed book and compared them with an online copy. The MIT licence text is reproduced below as the licence requires.
- The Reference line under each card comes from the same dataset (hadith source and grading as printed in the book).
- Spot check: the texts were compared word by word (without diacritics) with the entries on https://sunnah.com/hisn. All entries match except these, which are additions or wording, not different duas:
  - Morning and evening #1: an opening line ("al-hamdu lillahi wahdah, was-salatu was-salamu ala man la nabiyya ba'dah") that the sunnah.com list does not have. The dataset has it from the printed edition, with its reference (Abu Dawud 3667). It can be dropped if a shorter list is preferred.
  - Evening #4, #7, #8, #17: the evening wording written out in full (amsayna...), where sunnah.com only has brackets.
  - Spelling and diacritics (for example "as-samawat").
  - Sleep: the dataset adds the "a'udhu billah" line on Ayat al-Kursi cards, a differently worded Surat as-Sajda and al-Mulk entry (#14) and a longer "raghbatan wa rahbatan" dua (#15).
  - Waking #3: the dataset adds the night-waking dua with its virtue wording.
  - After prayer #4: "marratan wahidah" wording in the tasbih count note.
- After-prayer counters: 33 / 33 / 33 then the tahlil (Sahih Muslim 597). Another narration has takbir 34 (Sahih Muslim 596). The page shows this as a note.
- "Hasbiya Allah" seven times is included because Hisn al-Muslim includes it. Its chain is disputed, so the morning and evening cards show a caution line (the `note` field in assets/adhkar.js, shown under the text). Checked in the data with node; NOT yet seen rendered in the real mslm-app window.

## MIT License (asellam/HisnElMuslim)

Copyright (c) 2021 Abdellah SELLAM

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
