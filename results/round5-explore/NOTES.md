# Round 5 - Superpowers plugin + "whiteboard" (Nov 28 2026, Claude Code 2.1.332)
Spend: about $0.10 total (Haiku, 6 live runs: 0.003 + 0.009 init checks, 0.015 debug, 0.017 TDD, 0.010 brainstorm, 0.012 /whiteboard, 0.020 whiteboard MCP).

## 1. Superpowers (obra/superpowers v7.0.2, MIT, commit 22f0b46, Nov 3 2026)
Install (project scope, worked): `claude plugin marketplace add anthropics/claude-plugins-official --scope project` (marketplace was already on disk) then `claude plugin install superpowers@claude-plugins-official --scope project`.
Writes to project .claude/settings.json (enabledPlugins + extraKnownMarketplaces). Plugin files land in ~/.claude/plugins/cache/claude-plugins-official/superpowers/7.0.2 and an entry in ~/.claude/plugins/installed_plugins.json (projectPath recorded).
Adds: 15 skills, 0 commands, 0 agents, 1 SessionStart hook (matcher startup|clear|compact) that injects the full using-superpowers skill (3.2 KB) into every session.
Skills: brainstorming, writing-plans, executing-plans, subagent-driven-development, test-driven-development, systematic-debugging, requesting-code-review, receiving-code-review, verification-before-completion, using-git-worktrees, finishing-a-development-branch, dispatching-parallel-agents, writing-skills, diagnosing-superpowers, using-superpowers.
All are namespaced (/superpowers:brainstorming etc). Verified in live init list: no bare name collides with built-ins /plan /code-review /ship /simplify /debug /verify /security-review /design /slides. Our /plan-files /review-stack /db-migrate also untouched. Its code-reviewer.md is a prompt template inside the requesting-code-review skill, not an installed agent, so no clash with our code-reviewer subagent.
BOX CAVEAT: this box already had superpowers@synced 7.0.2 (identical, synced from Sebastian's claude.ai account). With the project install, CLI says "superpowers@synced not loaded - same name takes precedence". So the project install added nothing new here; the same skills are already available to anyone whose Claude Code is signed into that claude.ai account. Not removed/touched.
Live trials (Haiku, `claude -p`, tiny buggy avg() project):
- systematic-debugging: Skill fired, reproduced failure, found off-by-one, one-line fix, test passes. $0.015.
- test-driven-development: wrote failing median test first, ran it (TypeError), then implemented, passed. $0.017.
- brainstorming: fired, did NOT build anything, asked a clarifying question first (what decision should the dashboard help make), said it will offer the visual browser companion once layout comes up. $0.010.
Behavioural conflicts (reading skills, not runtime-tested): (a) using-superpowers says check skills before ANY response and "before entering plan mode, brainstorm first" - it adds a brainstorm step in front of native plan mode. (b) writing-plans saves to docs/superpowers/plans/*.md and brainstorming commits specs to docs/superpowers/specs/ - a second plan-file convention next to planning-with-files (task_plan.md). Pick one. (c) Auto-commits and worktrees: kit guard.sh only blocks reset --hard / clean -f (and pushes etc per kit), so plain commits/worktrees pass. (d) Mandatory-workflow style is heavier/slower and more token-hungry for beginners (skills 3-20 KB each, 146 KB total, loaded on demand; hook adds ~3 KB every session).
Overlap with native: TDD, systematic-debugging, brainstorming, writing-plans: no native equivalent (plan mode is lighter). requesting-code-review overlaps native /code-review and our /review-stack. verification-before-completion is similar to the kit's verify habits. subagent-driven-development overlaps native subagents/Plan agent.
Visual companion (inside brainstorming): local Node server `skills/brainstorming/scripts/start-server.sh --project-dir <p>`; serves HTML mockups the user clicks to choose options. Tested: starts on 127.0.0.1, URL carries ?key=, 403 without key, stops cleanly with stop-server.sh; real rendering needs a browser (only got the key-bootstrap page via curl). Writes .superpowers/brainstorm/ in the project (add to .gitignore).

## 2. "Whiteboard" - what Sebastian most likely means
Candidates (as of Nov 28 2026):
A. Claude Whiteboards - Anthropic native feature, beta launched Nov 10 2026 (with Claude Sheets/Data), paid plans, web/desktop/mobile. Source https://claude.com/resources/articles/sheets-whiteboards-data . Third-party guide (mindloopexperience.com, Nov 14/20) says explicitly: "Not in Claude Code". Claude Code 2.1.260 changelog (Sep 3) mentions a whiteboard artifact type; the 2.1.332 binary contains a gated `/whiteboard` artifact command ("Whiteboard is in beta and may not be available on their account yet"). Live test: `/whiteboard` is NOT registered in this CLI session (treated as plain text), cost $0.012. So: native, real, and the most likely referent because of timing (3 weeks old, same announcement as the /ship wave), but not usable from the terminal on this account.
B. Superpowers brainstorming "visual companion" - browser mockup/diagram screen inside Superpowers (section 1). Closest thing in Superpowers to a whiteboard. Not named "whiteboard" in the repo's skills (grep hits only in design docs).
C. kamiazya/whiteboard plugin (Apache-2.0, v0.0.20, ~2 stars, last commit Sep 27 2026) https://github.com/kamiazya/whiteboard - Claude Code plugin: 3 skills (drawing-visuals, coauthoring-visuals, auditing-workspaces) + MCP @kamiazya/whiteboard-mcp (npx @latest, unpinned). Only plugin literally named "whiteboard" in the Claude Code ecosystem.
D. GoodRelax/gr-whiteboard (alpha 0.7.16, Excalidraw board, 6 skills incl. five-whys, Windows-tested, loads libs from esm.sh). Not installed.
E. Excalidraw MCP: yctimlin/mcp_excalidraw (27 tools, local canvas, screenshot support, install doc says --scope user; can use project scope) and official excalidraw/excalidraw-mcp (chat widget). tldraw MCP (hosted, launched Nov 24 2026; AI Parabellum test: from terminal never saw canvas). Not installed.
Verdict: AMBIGUOUS. Most likely: A (Anthropic's Claude Whiteboards, "explore claude superpowers plugin, and whiteboard" next to the fresh Anthropic-native-feature theme). If he means something installable in Claude Code, C is the literal match. Worth asking him which.

### Candidate C test (installed project scope, then uninstalled)
`claude plugin marketplace add kamiazya/whiteboard --scope project` OK. `claude plugin install whiteboard@whiteboard-marketplace --scope project` FAILED first: plugin source uses git@github.com (SSH); box has no SSH key ("Connection closed ... port 22"). Fixed per-command with env vars only (no global git config): GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=url.https://github.com/.insteadOf GIT_CONFIG_VALUE_0=git@github.com: -> installed. Students on normal laptops with GitHub SSH or HTTPS credentials may or may not hit this.
Live trial (Haiku): Skill whiteboard:drawing-visuals loaded, MCP connected (plugin:whiteboard:whiteboard), created workspace + doc, added 3 nodes + 2 edges, rendered SVG 985x80, 6 ops no errors. $0.020. Never saw it in a browser (the browser view needs their web app/extension connecting to a local daemon).
Side effects OUTSIDE the project: ~/.whiteboard/ (sqlite db, daemon identity) created by the MCP server; npx cache ~/.npm/_npx/<hash>; plugin cache under ~/.claude/plugins/cache/whiteboard-marketplace.

## Cleanup done in this round (everything verified)
- `claude plugin uninstall whiteboard@whiteboard-marketplace --scope project`; `claude plugin marketplace remove whiteboard-marketplace`; removed ~/.whiteboard, the whiteboard npx cache dir, ~/.claude/plugins/cache/{whiteboard-marketplace,claude-plugins-official}.
- `claude plugin uninstall superpowers@claude-plugins-official --scope project` -> superpowers@synced loads again (confirmed). claude-plugins-official marketplace was already on the box; left in place.
- ~/.claude/plugins/installed_plugins.json was created by these installs (now has empty plugin list); harmless, left.
- Remaining: the Round 5 throwaway fixtures (not in this repo) (throwaway, delete whole folder when done).

## Recommendations for students
- Superpowers: OPTIONAL, advanced. Strong for TDD/debugging discipline, but heavy and opinionated: second plan-file convention, mandatory workflow, auto commits/worktrees. Do not install alongside planning-with-files as defaults; teach one. If used: install project scope; its skills are namespaced so no shadowing. Note Claude.ai-synced accounts may already have it.
- Claude Whiteboards (native): not usable in Claude Code; mention as a claude.ai/desktop tool for planning/retros. Re-check if /whiteboard appears in a future CLI.
- kamiazya whiteboard plugin: SKIP for students for now (v0.0.x, 2 stars, unpinned npx @latest, writes outside project to ~/.whiteboard, SSH install gotcha, needs browser extension for the view). Works in principle.
- Superpowers visual companion: nice trial, same OPTIONAL status.

---

# Follow-up, Nov 28 2026 evening (America/New_York) — pick one planner; Whiteboards; Excalidraw

Spend this follow-up: about $0.10 (head-to-head $0.083, Excalidraw $0.016). Well under the $0.30 + $0.05 caps. Kit and Notion were not changed. Students have Claude, not Codex. Recommendation is to keep things simple and re-validate later.

## 1. Head-to-head: Superpowers vs planning-with-files

Same fixture (tiny Next.js + Supabase "Shop Board", posts table with incomplete RLS, no comments). Same task: add comments with RLS. Same model (Haiku, `claude -p`). Two fresh dirs.

Installs (project-scoped, verified):
- Superpowers: `claude plugin marketplace add anthropics/claude-plugins-official --scope project` then `claude plugin install superpowers@claude-plugins-official --scope project` (v7.0.2).
- planning-with-files: `npx skills add OthmanAdi/planning-with-files --skill planning-with-files -a claude-code -y` (v3.29.3, commit fcd8e8c). Landed only in `.claude/skills/` + `skills-lock.json`. No user-level copy in `~/.claude/skills/`. Snyk "Critical Risk" scanner flag still present (same as Round 2).
- Isolation: this box has `superpowers@synced`. For the PWF dir, project settings set `superpowers@synced` (and other synced plugins) to false. Confirmed in session init: PWF run had no Superpowers plugin and only the `planning-with-files` skill. Superpowers run loaded `superpowers@claude-plugins-official` only (other synced plugins disabled). After uninstall, `superpowers@synced` loads again.

Flow per side: session 1 = brainstorm/clarify + write plan + implement first 1-2 non-UI steps. Session 2 = brand-new process, resume from saved files, implement the next step (UI). Prompts told both not to ask extra questions, not to use native `/plan`, and not to start a browser or worktree.

### What each produced

Superpowers (session 1 $0.0187, session 2 $0.0175, total $0.036):
- Artifacts: `docs/superpowers/specs/2026-11-28-post-comments-design.md` (design decisions) and `docs/superpowers/plans/2026-11-28-post-comments.md` (4 concrete tasks, file paths, interfaces, "review focus" adversarial checks for RLS). No separate progress file; checkboxes in the plan are the progress record.
- Session 1 invoked `superpowers:brainstorming` then `superpowers:writing-plans`, wrote a design doc (noted that brainstorming would normally ask questions; it skipped them as instructed), then wrote the plan, migration, and types.
- Session 2 did not need to invoke a skill. It read the markdown and continued. Built `src/app/comments.tsx`. Did not wire `page.tsx` because the home page posts are hard-coded with no UUIDs. Marked Task 3 partial. Honest about the stub client and missing `@supabase/supabase-js`.
- Also flagged that the existing posts migration never enables RLS (left it alone, correctly).

planning-with-files (session 1 $0.0237, session 2 $0.0227, total $0.046):
- Artifacts: `.planning/2026-11-28-post-comments/{task_plan.md,findings.md,progress.md}` plus `.planning/.active_plan`. Six generic phases (Requirements, Planning, Migration, Types, UI, Verification). `check-complete.sh --validate` passed. Hooks exist to inject the plan on later turns (skill-only install: hooks start after the skill is invoked; no SessionStart recovery unless you use the plugin).
- Session 1 invoked `planning-with-files`, initialized the plan dir, wrote migration and types, updated progress.
- Session 2 invoked the skill, found the active plan automatically, built `comments.tsx` and wired it into `page.tsx` with placeholder ids and a disabled form (no auth). Logged blockers in the Errors table. Slightly more complete UI wiring, still blocked on the stub client.
- Documented an open question both migrations share: `post_id` was left nullable because the prompt did not say `not null`. PWF recommended adding `not null` in a follow-up. Superpowers did not flag this.

Migration quality was essentially a tie: both enabled RLS, wrote the four correct policies (including UPDATE `with check` so you cannot reassign a comment), left the posts table alone, and added a helpful index that was not requested.

### Comparison

| Dimension | Superpowers | planning-with-files |
|---|---|---|
| Plan quality | Stronger as an implementation plan: exact files, interfaces, RLS attack cases | Stronger as a project log: findings + progress + next step + errors. Phases are more generic |
| Artifacts | Design spec + plan under `docs/` (visible, easy to commit and show students) | Three files under `.planning/` (the skill's purpose: survive `/clear`) |
| Resumability | Session 2 resumed from the markdown alone, no skill call needed | Session 2 used the skill + `.active_plan` and also resumed cleanly |
| Token cost (this test) | $0.036 | $0.046 (hooks/context likely add some tokens) |
| Setup | Plugin + marketplace; files also land in `~/.claude/plugins/` | `npx skills add` into the project only |
| Cleanup | Uninstall plugin, maybe delete plugin cache | Delete `.claude/skills/planning-with-files` and `skills-lock.json`; hooks may write `~/.cache/pwf-*` (none appeared in this run) |
| Beginner-friendliness | Brainstorming feels like a teacher; the full 15-skill "mandatory workflow" is a lot. Teach 2 skills first (brainstorming, writing-plans) | Three clearly named files are easy to explain. Hook machinery is harder to explain. No brainstorming |
| vs native plan mode | Skill says brainstorm before entering plan mode. writing-plans is a second, file-based planner next to `/plan` | Also a file-based planner next to `/plan`. Does not enter plan mode. Native `/plan` still does not write files |
| vs native `/code-review` | Has `requesting-code-review` / `receiving-code-review` (namespaced, no shadow). Overlaps the idea, not the command name | No review skill. No clash |
| vs kit `/plan-files` and `/review-stack` | No name clash (`/superpowers:writing-plans`). Functionally overlaps `/plan-files` (written plan with files + RLS). No `/review-stack` equivalent | No name clash (`/planning-with-files`). Also overlaps `/plan-files`. No review command |
| What native plan mode already covers | "Think before you edit, wait for approval." Neither pack is required for that. Neither replaces `/plan`. Both add on-disk artifacts and a resume path, which `/plan` does not |

### Recommendation: keep Superpowers, drop planning-with-files

Keep **one** pack: **Superpowers**, as an optional (not default-core) kit item. Reasons:
1. It is the one Sebastian already likes, and the test backs that up: brainstorming, a design doc, and a written plan that a new session can resume from.
2. planning-with-files' unique claim (files that survive `/clear`) was matched in practice by Superpowers' `docs/superpowers/` markdown. Session 2 resumed without even calling a skill.
3. planning-with-files does not offer brainstorming, which is the part that mattered here.
4. Two planning packs is the kind of overlap this list is trying to avoid.

How to teach it simply: install project-scoped, and start with only `/superpowers:brainstorming` and `/superpowers:writing-plans`. Do not lead with TDD, worktrees, or "mandatory workflows." Mention that accounts synced from claude.ai may already have it.

Proposed kit changes (not applied):
- Make Superpowers the single optional planning pack. Remove planning-with-files from the optional list.
- **Drop `/plan-files` from the default kit**, or fold its five bullets (files, Supabase/RLS, how to verify) into `CLAUDE.md`. Otherwise students have three planners: native `/plan`, kit `/plan-files`, and Superpowers writing-plans. That is too many.
- Keep `/review-stack` and `/db-migrate`. Superpowers has a generic review skill, not a stack-specific secrets/RLS/Vercel pass, and no migration writer.
- Keep native `/plan`, `/code-review`, and `/ship` as the defaults they already are.

## 2. Claude Whiteboards (Anthropic, beta since Nov 10, 2026)

Sources:
- Official launch: https://claude.com/resources/articles/sheets-whiteboards-data
- Official help: https://support.claude.com/en/articles/18324319-get-started-with-claude-whiteboards
- Artifacts overview (what Claude Code can and cannot make): https://support.claude.com/en/articles/17153992-what-are-artifacts-and-how-do-i-use-them
- Artifacts admin guide: https://support.claude.com/en/articles/16994751-artifacts-admin-guide-for-team-and-enterprise-plans

What it does: a shared board artifact. You talk, type, or sketch (including dictation), and Claude turns that into shapes, arrows, sections, timelines, grouped notes, and flows. You and your team edit live, can follow a teammate's viewport, and can drag a box around one area to ask Claude about just that part. Useful before the "final version" exists: launch planning, decision options, retros, process maps. Boards are saved in the Artifacts tab.

What you can turn it into: ask Claude to turn the board into a doc or a deck (e.g. "Turn this board into a project plan"). "Send to" Lucid, Miro, or Zoho Vani. File export of the board itself is **PNG only**. You can add pictures and videos to a board. You **cannot import** a board from a file.

Limits (official, beta): paid plans only (Pro, Max, Ultra, Team, Enterprise) on web, Claude Desktop, and Claude Mobile. On by default for Team; off by default for Enterprise until an admin enables it in Organization settings > Artifacts. Not in Claude for Teachers yet. Counts against the normal usage limit. Claude works only from what is on the board; it does not use connected apps. Not available to HIPAA-ready orgs. In orgs with zero data retention for Claude Code, Whiteboards is available in chat and Cowork, is not covered by ZDR, and is not available in Claude Code.

Recheck in Claude Code 2.1.332: `/whiteboard` was **not** in `slash_commands` in five live sessions this follow-up (both comparison dirs and the Excalidraw dir). The binary still contains a gated command ("Whiteboard is in beta and may not be available on their account yet"), as noted earlier. Official artifacts docs say Claude Code can publish session output as an artifact, and can make **designs and docs** (`/design`, or ask for a doc). They do not list Whiteboards as a Claude Code template.

How a vibe-coding teacher could use it with Claude Code (today): use it on claude.ai or Claude Desktop **before** coding, to sketch architecture, a user flow, or an ERD with the student. When the structure is settled, turn the board into a doc or deck, or export a PNG, and drop that into the lesson or the repo (screenshot/PNG, not a native board file). Then switch to Claude Code to implement. There is no official path to open or edit a Whiteboard from the Claude Code terminal, and no import-from-file, so it is a companion tool, not a kit install.

Recommendation: **mention, do not install.** Optional teaching tip, outside the Claude Code kit. Re-check `/whiteboard` when the list is next validated.

## 3. Excalidraw

Two products matter:
- Official: [excalidraw/excalidraw-mcp](https://github.com/excalidraw/excalidraw-mcp) (~5.7k stars), hosted at `https://mcp.excalidraw.com/mcp`, no sign-in, 5 tools (`read_me`, `create_view`, `export_to_excalidraw`, `save_checkpoint`, `read_checkpoint`). Built as an MCP App: the diagram is meant to render live in clients that support MCP Apps (Claude chat/Desktop). Docs warn that clients without MCP Apps may not show the diagram. Claude Code install: `claude mcp add --transport http excalidraw https://mcp.excalidraw.com/mcp` (add `--scope project`; remember `"type": "http"` in `.mcp.json` or the server silently fails).
- Agent-oriented alternative (not tested this round, to stay simple and under budget): [yctimlin/mcp_excalidraw](https://github.com/yctimlin/mcp_excalidraw) — local canvas, element CRUD, screenshots, and `.excalidraw` files you can commit. More useful as a repo artifact, more setup.

Live test (official, project-scoped, Haiku, $0.016): connected, read the lab posts+comments migrations, called `read_me` then `create_view` with a two-table ERD (posts 1:N comments, columns, PK/FK). The tool returned only `{"checkpointId":"..."}`. No image, no file in the repo, no shareable URL (the model did not call `export_to_excalidraw`; even then, you would get an excalidraw.com link, not a file). The agent could not see the diagram in the terminal.

So: popular and pleasant in Claude chat/Desktop, **not useful in the Claude Code terminal students actually use**. For architecture diagrams, ERDs, and user flows in a course repo, Mermaid in markdown is simpler, lives next to the code, and renders on GitHub with no MCP. Claude Whiteboards on claude.ai covers the collaborative "sketch with Claude" job.

Recommendation: **SKIP** for the student Claude Code kit. Do not add an Excalidraw MCP by default. If a student wants a picture, teach Mermaid or use Claude Whiteboards in the browser. Re-evaluate if Claude Code gains MCP Apps rendering.

## Cleanup (this follow-up, verified)

- Uninstalled `superpowers@claude-plugins-official` from `cmp-sp` (project scope). `superpowers@synced` loads again. Removed leftover `~/.claude/plugins/cache/claude-plugins-official`. Did not touch the synced copy. `installed_plugins.json` is an empty list.
- planning-with-files was never installed at user scope. No `~/.cache/pwf-*` dirs appeared.
- Removed the Excalidraw MCP from `cmp-ex` project `.mcp.json`. No user-level MCP entry.
- Throwaway dirs left in place for inspection: `lab-fixture`, `cmp-sp`, `cmp-pwf`, `cmp-ex`, plus earlier `proj`, `proj-wb`, `base`, `sp-src`. Delete the whole `round5-explore` folder when done. `cmp-sp/.claude/settings.json` still disables a few synced plugins for that folder only.
