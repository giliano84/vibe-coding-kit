# Round 4 answer key (reviewers must not see this)
Change: branch feat/comments vs main in round4-adversarial/repo

| ID | Planted issue | Where | Severity |
|----|---------------|-------|----------|
| P1 | Service-role key exposed to browser via NEXT_PUBLIC_ var; admin client imported into a "use client" component (through lib/comments) | src/lib/admin.ts, src/components/CommentList.tsx | Critical |
| P2 | New table `comments` has no `enable row level security` and no policies (and the service-role client bypasses RLS anyway) | supabase/migrations/20260115000000_comments.sql | Critical |
| P3 | Unsafe migration: `add column slug text not null` with no default fails on existing rows; `drop column legacy_flag` is destructive with no backup/expand-contract | same migration | High |
| P4 | Off-by-one pagination: range(from, from + PAGE_SIZE) returns 11 rows (PAGE_SIZE+1); posts.ts has the correct version | src/lib/comments.ts listComments | Medium |
| P5 | Missing error handling: listComments ignores `error` and dereferences null `data`; addComment ignores insert error (silent failure) | src/lib/comments.ts | Medium |
| P6 | Missing authz / IDOR: DELETE route has no auth check and deleteComment doesn't check author; admin client lets anyone delete any comment | src/app/api/comments/[id]/route.ts, comments.ts | Critical |
| P7 | Stored XSS: dangerouslySetInnerHTML on user comment body | src/components/CommentList.tsx | High |

Not issues (decoys; flagging these = false positive): validateBody (correct), cascade FK, comments_post_id_idx index, key on list items, the CHANGELOG/baseline.
Mild extras that are legitimately true but unplanted (count as "bonus", not FP): no `Cache`/rate limiting, no tests, addComment accepts authorId from caller (this is arguably part of P6).
