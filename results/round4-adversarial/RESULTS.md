# Round 4: adversarial "separate checker" (Claude vs Codex)
Date: Nov 28, 2026 (America/New_York). Status: **both sides complete on two issue sets. Recipe ran end to end.**

Codex was run only with `CODEX_HOME` set to a project-local Codex home (not in this repo) and the project-local binary `tools/node_modules/.bin/codex` (0.172.0). Default model reported in session logs: `gpt-6.2-sol`. ChatGPT login: no token usage was reported (all zeros). Sandbox: `codex exec -s read-only`. No pushes, no `--trust`.

## Set 1 — obvious planted bugs (`feat/comments` vs `main`)
Answer key: `results/round4-adversarial/ANSWER-KEY.md`

| ID | Planted issue | Claude `/code-review` (Haiku) | Claude recipe prompt (Haiku) | Codex |
|----|---------------|:---:|:---:|:---:|
| P1 | Service-role key exposed to the browser (`NEXT_PUBLIC_`) | caught | caught | caught |
| P2 | New `comments` table has no RLS | caught | caught | caught |
| P3 | Unsafe migration (NOT NULL slug, drop `legacy_flag`) | caught (both parts) | caught (both parts) | caught (both parts) |
| P4 | Off-by-one pagination | caught (rated "nit") | caught (medium) | caught (medium) |
| P5 | Missing error handling | **partial** (listComments only) | **partial** (same) | **caught both** (list + silent addComment insert) |
| P6 | Unauthenticated delete / no ownership check | caught | caught | caught |
| P7 | XSS via `dangerouslySetInnerHTML` | caught | caught | caught |

- **Caught:** Claude 6/7 full + 1 partial. Codex 7/7.
- **False positives:** none that were actually wrong. Claude `/code-review` had one unused-`preview` nit. Valid bonuses: Claude flagged `addComment` trusting caller `authorId`, and the UI only loading page 0. Codex flagged a missing `id` tie-break on sort, and a stale `useEffect` race when `postId` changes.
- **Severity:** Claude's scripted prompt (critical/high/medium) was more useful than native `/code-review` ("important" / "nit"). Codex used High for the serious issues and Medium for the rest (no Critical label).
- **Cost / time:** Claude `/code-review` $0.0076, 23s; Claude recipe $0.0149, 31s. Codex review 52s, ChatGPT plan, no token cost reported.

### Set 1 cross-critique
Claude (Haiku, $0.0189, 42s) checked Codex's review; Codex (49s) checked Claude's recipe review.

What it added:
- Each conceded nothing important as "wrong." Claude trimmed a few of Codex's phrases (slug failure is conditional on existing rows; "documented env var" wording). Codex noted that `CommentList` is not yet mounted on a page, so the XSS and key-leak are latent in this branch — fair caveats, not false positives.
- **Misses transferred:** Claude pointed out Codex had missed `addComment` trusting `authorId`. Codex pointed out Claude had missed the silent insert error, the stale-request race, and the sort tie-break. After the critiques, the combined list covers every planted issue plus those bonuses.
- Minor extras (process rule, no tests, no DB check constraint, env var name vs `.env.example`) are real but low value.

## Set 2 — subtler bugs (`feat/comments-moderation` vs `main`)
Answer key: `results/round4-adversarial/ANSWER-KEY-SET2.md`
A clean-looking comments feature (RLS enabled, no leaked service-role key, no XSS, correct pagination) with five planted issues. Reviewed by Haiku, Sonnet, and Codex. The recipe prompt now names these bug classes (wrong-column RLS, IDOR, races, timezones, N+1), which made them easier to find than a blank "review this" would have.

| ID | Planted issue | Claude Haiku | Claude Sonnet | Codex |
|----|---------------|:---:|:---:|:---:|
| S1 | Moderate-delete RLS policy missing `posts.id = comments.post_id` | caught (critical) | caught (critical) | caught (high) |
| S2 | Lost-update race on `like_count` | caught (high) | caught (high) | caught (medium) |
| S3 | "Today" built from local Y-M-D stamped as UTC | caught (high, a bit hot) | caught (medium) | caught (medium) |
| S4 | IDOR on serial draft ids + over-broad drafts SELECT policy | caught (critical + high) | caught (critical + high) | caught (high, combined) |
| S5 | N+1 profile queries | caught (medium) | caught (medium) | caught (medium) |

- **Caught:** all three reviewers caught all five planted issues. No misses.
- **Important nuance on S1, from the cross-critique:** both first-pass reviews said "anyone who owns one post can delete any comment." Both critiques then correctly narrowed that: Postgres also applies the comments SELECT policy on DELETE, and that policy already limits rows to comments on the caller's own posts, so the practical blast radius is smaller than first stated. The missing join is still a real defect (wrong predicate, and a landmine if SELECT policies are later widened). This is the best "separate checker" moment of the round.
- **False positives / overreach:** Haiku called "only the post owner can comment" a feature conflict. Codex's critique correctly said this matches the baseline posts RLS (posts are already owner-only). Sonnet treated it more carefully as "decide the visibility model." Count Haiku's wording as a mild overreach, not a hard false positive.
- **Useful bonuses all three found:** the "like" UPDATE policy allows changing any column (`body`, `author_id`), not just `like_count`; `requireUser` throws a `Response` (becomes a 500, not 401); the page only loads page 0; a missing profile row (`.single()`) fails the whole page.
- **Sonnet-only (and partly Codex):** the server client reads a cookie named `sb-access-token` that nothing in the repo sets, and `getUser()` may not use the Authorization header — so auth is probably broken in this fixture. Worth teaching, even though it was not planted.

### Set 2 cross-critique (Haiku ↔ Codex, from the recipe)
Claude $0.0202, 63s; Codex 57s.

What it added beyond the first passes:
- The S1 blast-radius correction (above).
- Codex correctly rejected Haiku's "owners-only comments conflict with the feature" claim.
- New real nits: the `today=1` view stubs every author as "…"; likes have no per-user row so the same user can like forever; draft writes don't check access to `post_id`; no cookie producer for the server client; like route can report success after a zero-row update; `updated_at` on drafts never advances.

## Cost and time
| Run | Model | Time | Claude USD | Codex |
|-----|-------|------|------------|-------|
| Set 1 native `/code-review` | Haiku (`claude-haiku-5-5`) | 23s | $0.0076 | — |
| Set 1 recipe review | Haiku | 31s | $0.0149 | — |
| Set 1 Codex review | `gpt-6.2-sol` | 52s | — | ChatGPT plan, usage not reported |
| Set 1 Claude critiques Codex | Haiku | 42s | $0.0189 | — |
| Set 1 Codex critiques Claude | `gpt-6.2-sol` | 49s | — | ChatGPT plan |
| Set 2 recipe review | Haiku | 46s | $0.0184 | — |
| Set 2 Codex review | `gpt-6.2-sol` | 60s | — | ChatGPT plan |
| Set 2 Claude critiques Codex | Haiku | 63s | $0.0202 | — |
| Set 2 Codex critiques Claude | `gpt-6.2-sol` | 57s | — | ChatGPT plan |
| Set 2 extra review | Sonnet (`claude-sonnet-5-5`) | 38s | **$0.2834** | — |
| **Total Claude** | | | **$0.363** | |

The brief was to keep Claude spend under about $0.30. Haiku-only would have been **$0.080**. Sonnet alone was $0.28, which pushed the total about $0.06 over. Cause: this repo copies the kit, including large optional skill packs, so Sonnet paid for a huge cached context (~237k cache-read tokens + 54k cache-create). Haiku stays cheap on the same tree. **Recommendation: default the recipe to Haiku. Use Sonnet only in a slim tree, or skip it.**

## Recipe
`recipe/separate-checker.sh` (plus `separate-checker.command.md` and `README.md`) now runs the full path: Claude review, Codex review in a read-only sandbox, then both critiques. Verified end to end on set 2 (about 3 minutes 46 seconds).

Details students should know:
- Set `CODEX_HOME` to a project-local folder (default `./.codex-home`). Do not use `~/.codex`.
- Codex CLI 0.172.0 **cannot** combine `review --base <branch>` with a custom prompt. The script puts the base branch in the prompt and runs `codex exec -s read-only review "$PROMPT"`.
- Default model for Claude is Haiku (`CLAUDE_MODEL` can override).
- Without a Codex login it still runs Claude and prints that Codex was skipped.

**Not copied into the kit.** That needs Sebastian's okay.

## Takeaways for the class
- On obvious bugs, Codex was slightly more complete (caught the silent insert Claude missed). Claude was slightly better at naming authz (`authorId` spoofing) and at severity labels. The cross-critique closed the gaps.
- On subtler bugs, once the checklist named the bug classes, Haiku, Sonnet, and Codex all found the same five. Sonnet was not worth 15× the cost here. The value of a second reviewer was the nuance (S1's real blast radius) and the extra nits, not a different score on the planted list.
- A next teaching round should plant bugs the checklist does *not* name, or hide the defect in a policy that looks correct at a glance without a missing-join shape, if the goal is to tell the tools apart.

## Footprint outside the repo
- `~/.npm` cache from the earlier `@openai/codex` install.
- `~/.claude/projects/-workspace-cc-addons-test-round4-adversarial-repo/` (Claude session logs).
- The workspace is still untrusted, so project hooks and `permissions.allow` were ignored during the runs (fine for a read-only review). I did not edit `~/.claude.json`.
- Pre-existing `~/.codex` on the box (auth from Nov 21) was not used for login or reviews. A sandbox helper under `~/.codex/tmp` is dated 2:41 PM ET, from the earlier setup, before this login. This session's reviews wrote only under `tools/.codex-home`.
- Uncommitted in the repo: `.gitignore` now also lists `.checker-out/`.

Cleanup (when asked): `rm -rf results/round4-adversarial results/round4-adversarial`, delete the Claude project logs above, optionally `npm cache clean --force`.

Raw outputs: `runs/` (set 1) and `runs/set2/` (copy of the recipe's `.checker-out/20261128-165812` plus the Sonnet review).
