# Teacher Assistant recovery notes

Last packed: 2026-12-16 (Asia/Saigon)

## Current local full archive

- `TeacherAssistant-full-handoff-2026-12-16.zip` is stored beside the `NhanXet` workspace, outside the Git repository. It includes the current source, Git history, dependencies, `Class/`, a consistent SQLite snapshot, and local backups.
- The archive contains private student information. Transfer it only through a private method to an authorized machine/account; never commit or push it to the public remote. Gemini DPAPI key remains outside the archive and must be re-entered with `npm run key:set` when needed.

## Restore

1. Extract the archive into a new folder. It contains the current source tree, Git history, local `Class/` input files, dependencies, handoff documents, prior backups, and a consistent SQLite snapshot at `data/teacher-assistant.sqlite`.
2. Open that folder in Codex. Read `AGENTS.md`, `HANDOFF.md`, `NEXT_SESSION_PROMPT.md`, then `README.md` before changing code. The archive contains the current working files even when they were not committed to Git.
3. On the same Windows setup, try `npm run start:secure`. If the Gemini key is unavailable after restoring Windows or changing accounts, configure it again with `npm run key:set`; the archive intentionally does not contain the key. `npm start` starts without Gemini.
4. If the included `node_modules` does not match the restored Node/Windows environment, run `npm ci` from the project folder.
5. Keep `Class/`, `data/`, the archive, and all database backups local and out of the public Git repository. The archive contains private student information.

## Project checkpoint

- Local-first Node/Express + SQLite app; it is still an in-progress prototype, not a production multi-user service.
- The SQLite snapshot includes current class data and migration version 5. The class-wide parent message has per-session storage and version history in SQLite; no message is auto-sent to Zalo.
- Seven additional classes were imported from local `Class/*.txt` files; an existing class roster was reconciled without replacing its student identities. Existing demo/test class data was left untouched. Class codes and all student-level data remain only in the local SQLite/files.
- The teacher trait selector now has 25 concise options (12 strengths, 13 improvement signals), and each individual comment has its own copy button. Gemini is instructed to use full Vietnamese diacritics; the backend attempts one correction and rejects the draft if the text remains unaccented. These UI/Gemini changes need user runtime confirmation.
- The imported classes have 14 sessions each, current lesson positions from their files, and the available latest individual feedback records. PTA24 feedback revisions were appended so prior versions remain available. Class dates and schedules were not present in the source and remain blank.
- The database snapshot was checked with SQLite `integrity_check`; result was `ok`, and `foreign_key_check` returned no rows.
- Source changes currently in the working tree are not necessarily in the public Git remote. The archive captures them, including migration 005 and the class-feedback UI/backend work.
- Next practical step: restart/reload the local app, confirm the imported classes and current lesson selection, then generate/save a class-wide message and confirm it can be reloaded and edited. Gemini/UI runtime was not tested when this package was made.

For full decisions, limitations, and next work, see `HANDOFF.md` and `NEXT_SESSION_PROMPT.md`.
