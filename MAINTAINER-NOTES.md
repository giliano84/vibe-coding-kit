# Maintainer notes

The setup guide "Zero to Production with Claude Code, GitHub, Supabase & Vercel" is the source of truth. When the kit and the guide disagree, the kit changes to match the guide, unless the owner says otherwise. If the guide looks wrong, flag it to the owner. Don't change the kit to work around it.

To-do list for the repo owner before sharing this repo more widely. Delete each line when it's done, and delete this file when the list is empty. Keep the source-of-truth line above.

The test machine's nickname has been removed from the working tree (catalog notes, the shortlist, and the `results/` write-ups). Git history still contains it; history was not rewritten.

## Before sharing

- [ ] Rewrite for the real audience: private individuals building their own apps. Done on 2026-11-29 for the top-level docs, `kit/`, `instructor/`, `catalog/catalog.md` and `catalog/catalog.csv`. Still to do: the same wording in Notion (the catalog is exported from there, so the next sync would bring it back), the CSV column name "Teaching fit", the history files `catalog/shortlist.md` and `results/`, and whether to rename the `instructor/` folder.
- [ ] Decide whether the tester's first name should stay in `results/` (about 50 places), or use "the tester".
- [ ] Confirm the copyright line in `README.md`, then delete the sentence asking to confirm it.
- [ ] `instructor/CHANGELOG.md` mentions `guard.sh.orig` and `guard.sh.v2`, which aren't in the repo. Remove those mentions.
- [ ] The Anatomy row in `catalog/` installs with `-g`, which breaks the project-scope rule.
- [ ] The opening line mentions workflow automation for manufacturers; nothing in the repo covers it yet. Cut it or add the material.
- [ ] Add a pointer to the Zero to Production setup guide at the top of `README.md` once it has a public link.

## Testing still to do

- [ ] Re-run the live Round 1 checks with `guard.sh` v4 (only the mock suite has run so far).
- [ ] Test the kit on Windows and in Claude Code Desktop (hooks need bash and `jq`; the status line is terminal-only).
- [x] `@docs/app-spec.md` now ships as `kit/docs/app-spec.md`, so the import at the top of `CLAUDE.md` has a file to load. You still replace the `<name>` placeholder.
