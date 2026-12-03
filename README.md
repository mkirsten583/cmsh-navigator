# CMSH Navigator

Search Queensland coal mining safety legislation, recognised standards and guidance notes by asking questions in plain words. The tool suggests the relevant clauses, shows which Act and Regulation sections they rely on, and links related provisions across documents.

Runs in the browser (GitHub Pages). Since v2.0 your own data (saved searches, verifications, documents you add) is kept in **Supabase**, project *Browser Tools*, signing in with the same email and password as the Exercise Tool. **OneDrive is used only for backups.** Searching works without signing in.

## What's in this folder

| File | What it is |
|---|---|
| `index.html` | The app |
| `cmsh-setup.sql` | Run once in Supabase (SQL Editor) to create the tables and the private file bucket. Safe to run again |
| `parser.js` | Reads PDFs into sections and finds cross-references (used for documents you add) |
| `docs.json` | The built-in index of 34 documents: the Act (current as at 1 July 2026), the Regulation (current as at 1 September 2026), RS1–RS23, QGN9/15/22/26/32/35/36, the VCD hatch seals guideline and the RSHQ Compliance and Enforcement Policy (January 2025) |
| `pdfs/` | The source PDFs, so "Open PDF at page" works |
| `icon-180.png`, `icon-64.png`, `icon-512.png` | App icon ("Legislation Tool"): home-screen icon, browser-tab icon and the small logo beside the title |

## Set up (once)

1. **GitHub Pages** (done): repo `mkirsten583/cmsh-navigator`, *Settings → Pages → Deploy from a branch → main → / (root)*. App: `https://mkirsten583.github.io/cmsh-navigator/`
2. **Supabase:** open the *Browser Tools* project → **SQL Editor** → New query → paste all of `cmsh-setup.sql` → **Run**. Until this is done the page says the database tables are missing.
3. **Sign in:** open the app → **Sign in** (top right) → the same email and password as the Exercise Tool.
4. **Bring across your existing data (once):** **Backup** → **Sign in with Microsoft** → **Copy from the old OneDrive data**. It copies `cmsh-navigator-data.json` and the `documents/` you added into Supabase and changes nothing in OneDrive.
5. **First backup:** **Backup** → **Back up to OneDrive**.

Microsoft sign-in (Azure registration **CMSH Navigator**, client ID `05ddd0d6-958a-4762-b2c9-b60e17fd23d1`, personal accounts only, SPA redirect URI `https://mkirsten583.github.io/cmsh-navigator/`) is now needed only for backups and for saving a copy of a PDF report to OneDrive.

## Home screen and sign-in

- **Home** (top right) takes you back to the start screen: clears the search and filters, closes any open clause and returns to the Search tab.
- The Supabase sign-in is kept in the browser and renews itself; it works the same inside the home dashboard. **Sign out** ends it in that browser only.
- Before you sign in, saved searches and verifications are kept in that browser. They are copied into Supabase the first time you sign in.

## Where your data goes

| Where | Holds |
|---|---|
| Supabase table `cmsh_docs` | one row per document code: verification date and note, "newer version" date, documents you added or replaced (with earlier copies, so you can revert) |
| Supabase table `cmsh_searches` | saved searches |
| Supabase bucket `cmsh-files` (private) | the section index (.json) and original PDF of each document you add, stored as `<user id>/<file id>` |
| OneDrive `marc.kirsten\Browser Tools\Legislation\Backup` | backups: `cmsh-backup-<date>_<time>.json.gz` (Backup button) and `cmsh-backup-auto-…` (daily Windows script), plus `Backup\Files` (copies of the stored files) |
| OneDrive `…\Legislation\reports` | PDF reports you choose to save to OneDrive |
| OneDrive `…\Legislation\cmsh-navigator-data.json` and `documents\` | the old v1 data, no longer written. Keep for a few weeks after copying, then archive |

On the PC the folder is `C:\Users\Marc.Kirsten\OneDrive\marc.kirsten\Browser Tools\Legislation`. The daily backup script `browser-tools-backup.ps1` (project copy) has a Legislation entry.

**Backup panel:** *Back up to OneDrive* (reads both tables, saves the dated `.json.gz`, checks it reads back, copies any new stored files), *Import a backup file* (adds only missing records, restores missing files from `Backup\Files` when signed in to Microsoft), *Copy from the old OneDrive data* (one-time move from v1).

## Using it

- **Search**: type a question. Results rank matching clauses; the panel on top lists the Act/Regulation sections those clauses cite. Filter by Act & Regulation, standards, or guidance & policies.
- **Match**: next to the filters. **Best match** ranks clauses by relevance (including related terms such as SSE / site senior executive). **All words** only shows clauses containing every word in your question. **Exact phrase** only shows clauses containing your words together, in order. Words in "quotes" must always appear together, whichever setting is on. The setting is remembered, and saved searches keep the setting they were saved with.
- **Reader**: references in the text are clickable. The side panel shows what the clause cites, what cites it, other documents relying on the same provisions, and similar wording elsewhere. **← Back** (top of the reader) returns to the previous clause, document or reference page, one step at a time; a new search or **Home** starts a fresh trail.
- **Cross-reference map**: every Act and Regulation section cited across the library, with the citing documents.
- **Library & versions**: version and date read from each PDF, status flags (over 5 years old, cites the repealed 2001 Regulation, newer version recorded), **Mark verified**, **Record newer version**, **Replace** and **Revert**.
- **Saved searches**: save a question with a description and keywords; filter by keyword; re-run any time.
- **Export PDF**: from any search (or the **PDF** button on a saved search) create a PDF report: the question, filters, date and library versions, the legislation the results rely on, and each matching clause with its source, version and page. Choose how many results and whether to include the full clause text. When signed in to Microsoft (Backup panel), a copy can also be saved to `Browser Tools/Legislation/reports/` in OneDrive.

## Adding or replacing documents

When RSHQ or legislation.qld.gov.au publishes a newer version, download the PDF and use **Replace** on that document in **Library & versions** (or **Add a new document** for something new — any text-based PDF works, e.g. RSHQ policies, safety alerts, site procedures; set the type to *Policy / other* and give it a short code). Check the detected details and save. Added documents are stored in Supabase and appear on every device you sign in on; the previous copy is kept so you can revert.

## Updating the built-in documents

To change the built-in set (`docs.json` + `pdfs/`), ask Claude to rebuild it and upload the new files to the repository. Documents added through the app don't need this; they live in Supabase.
