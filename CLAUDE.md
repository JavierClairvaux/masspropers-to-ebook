# CLAUDE.md

Turns a Gregorian date into an EPUB of that day's 1962 Missal propers, in
Spanish (Platense) or English (Douay-Rheims). Python stdlib only, plus Perl
with `CGI.pm` for the DivinumOfficium engine. README.md covers the design and
the citation quirks in depth; this file covers operating the repo.

## This checkout is production

The copy at `~/Projects/masspropers-to-ebook` on media-backup is what cron
runs. When it disagrees with GitHub, favor the state here: compare trees first
(`git diff master origin/master`), and never `reset --hard`, `checkout .` or
`git clean` to get past a divergence.

`divinum-officium` always shows as modified, and that is expected. Its working
tree holds over a thousand lines of uncommitted Spanish prayers that
exist in no commit. `git submodule update --force`, or any reset
or checkout inside it, destroys them.

## Commands

```bash
python3 -m masspropers.cli 2026-12-27 --list         # resolve only, no EPUB
python3 -m masspropers.cli 2026-12-27                # Spanish
python3 -m masspropers.cli 2026-12-27 --lang en --latin   # English, as cron does
python3 -m masspropers.cli 2026-12-25 --mass 3       # Christmas: 1 midnight, 2 dawn, 3 day
python3 read_epub.py output/es-navidad-dia.epub      # dump the text to check it
```

There is no test suite. To check a change, build to `-o /tmp/x.epub`, read it
with `read_epub.py`, and compare a rebuild of a recent date with the copy in
`output/`.

## Pipeline

- `generate-sunday.sh` (cron, Saturday 20:00 UTC) always builds **tomorrow**,
  es and en, then copies to `calibre-web/ingest/`. To build any other date,
  call the CLI directly.
- `backup-output.sh` (cron, Saturday 21:00 UTC) mirrors `output/` to cabfam-ser
  with `rsync --delete`, so a file deleted here disappears from the backups too.
- Calibre-Web-Automated imports from `calibre-web/ingest/` and deletes the
  file. Copy to a hidden `.name.partial`, then `mv`, so it never sees half a
  file. The permanent copy is the one in `output/`.

## Gotchas

- Filenames carry no year. If the file exists the CLI prints "already exists;
  skipping" and no "Wrote" line, which makes `generate-sunday.sh` fail. Use
  `--force` to rebuild. This will bite when a Sunday recurs the next year.
- Several days share a slug: any Christmastide day without a numeral becomes
  `x-navidad` (Sunday in the Octave, Epiphany). Weekdays of one week collide
  too. Pass `-o` when building those.
- Pages are cached in `cache/` per date. After editing DivinumOfficium text,
  pass `--no-cache`.
- A citation the grammar cannot read is dropped **silently** as a label.
  Compare sections with the Latin source for unusual feasts, and fix typos in
  `CORRECTIONS` in `citations.py`.
- `output/` also holds `segneri-*` files, which this tool does not produce.
