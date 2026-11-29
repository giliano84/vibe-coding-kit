# Maintainer notes

To-do list for the repo owner before sharing this repo more widely. Delete each line when it's done, and delete this file when the list is empty.

## Before sharing

- [ ] Replace the test machine's nickname with "test machine" everywhere. It's in the Notes column of `catalog/catalog.md` and `catalog/catalog.csv` and in the `results/` write-ups (about 57 places). It's not appropriate for a public repo.
- [ ] Rewrite for the real audience: private individuals building their own apps, not students in a class. "student" appears about 105 times and "class" about 18 times, mostly in `README.md`, `catalog/` and `results/`.
- [ ] Decide whether the tester's first name should stay in `results/` (about 50 places), or use "the tester".
- [ ] Confirm the copyright line in `README.md`, then delete the sentence asking to confirm it.
- [ ] `kit/CHANGELOG.md` mentions `guard.sh.orig` and `guard.sh.v2`, which aren't in the repo. Remove those mentions.
- [ ] The Anatomy row in `catalog/` installs with `-g`, which breaks the project-scope rule.
- [ ] The opening line mentions workflow automation for manufacturers; nothing in the repo covers it yet. Cut it or add the material.
- [ ] Add a pointer to the Zero to Production setup guide at the top of `README.md` once it has a public link.

## Testing still to do

- [ ] Re-run the live Round 1 checks with `guard.sh` v4 (only the mock suite has run so far).
- [ ] Test the kit on Windows and in Claude Code Desktop (hooks need bash and `jq`; the status line is terminal-only).
- [ ] Check that `@docs/app-spec.md` at the top of `CLAUDE.md` is harmless in a repo that doesn't have that file yet.
