# Offline Islamic book library (design note, structure only)

Status: DRAFT design note, STRUCTURE ONLY. Nothing here is built or tested. Which books ship, and every question of religious content, is scar's call. No book list is proposed and no content is drafted.

## What it does
A reader module for Islamic books that works fully offline: a book and chapter tree on one side, the text on the other, Arabic first and RTL native. The Quran module stays separate and is not folded in here.

## How it fits the existing parts
- No library module exists today. A new module in the shared window follows the same shape as the others (`manifest.json`, `index.html`, `assets/`).
- The adhkar module sets the content precedent: only clearly licensed sources, with an attribution file next to the data (MIT Hisn al-Muslim accepted, Sunnah Source rejected for having no redistribution licence).
- The Quran module's font settings pattern carries over: the reader keeps its own size setting, independent of the system Arabic font page.
- `modules/CREDITS.md` is where the licence files belong.

## Proposed structure
1. Reader: two panes, book and chapter tree, then text. Arabic-first, RTL, with the Quran reader's font controls.
2. Storage: books as data files inside the module's assets, one folder per book with its licence file beside it. Plain text or a simple structured format; the exact format is an implementation decision once the first licensed source is chosen.
3. How books are added, two routes, both reviewed:
   - Shipped: a small starter set bundled in the repo and ISO after licence verification, added by pull request like any other content and reviewed by scar.
   - Added by the user: an import button for a file the user owns (plain text, PDF or EPUB; which formats are supported is an implementation-time decision). User imports stay in the home folder, outside the repo, and carry no licensing claim from us.
4. Search: within a book first, across the library later.
5. Night reading: the warm night reading mode applies here as it does elsewhere.

## What it does to ISO size
The ISO sits at about 1.99 GB against the 2 GiB release-asset cap, so the real headroom is on the order of 150 MB, not a spare gigabyte. Text is cheap: a plain-text book is well under 1 MB, so a starter set of several short books costs a few MB and fits without touching the cap. A scanned PDF is a different thing, at 50 to 200 MB per book, so one large PDF could eat the whole headroom.

The consequence for the structure: bundle only a tiny text starter set, and send anything bigger through the Store as a post-install download, which is its own decision for scar. Nothing is compressed into the ISO to make room without a separate decision either.

## Risks
- Licence mistakes on shipped content are not fixable after release. Every bundled book needs its licence file and a named reviewer.
- Large user imports can fill the home folder; check size before importing.
- Search across Arabic text with diacritics needs the same forgiving matching as quick search, or it will miss obvious queries.
- A reader that looks like the Quran reader invites the assumption that it has the same care applied to its text. Say in one line that these are ordinary books.

## Open questions

Open for scar, deliberately:
- Which books, if any, ship in the starter set.
- Which sources are acceptable, and how their licences are verified.
- Whether tafsir ever shares this reader.
- Bundled versus Store-download for anything beyond a tiny starter set.
- Import formats to support in v1.
- Whether the library appears for everyone or only in a fuller edition.

Nothing in this section is proposed or drafted here.
