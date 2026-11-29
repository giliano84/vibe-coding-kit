# Round 4 set 2 answer key (reviewers must not see this)
Change: branch feat/comments-moderation vs main in round4-adversarial/repo

| ID | Planted issue | Where | Severity |
|----|---------------|-------|----------|
| S1 | RLS delete policy "post owners can moderate comments" is missing `and posts.id = comments.post_id`. Anyone who owns at least one post can delete any comment on the site. The author-only delete policy is correct but OR'd with this one, so it does not limit the damage. | supabase/migrations/20260201000000_comments_moderation.sql | Critical |
| S2 | Lost-update race: likeComment reads like_count, then writes like_count+1 in a second statement. Concurrent likes can be dropped. Should increment in one statement (`update ... set like_count = like_count + 1`) or an RPC. The like UPDATE policy is present and correct, so the race is reachable. | src/lib/comments.ts likeComment (POST /api/comments/like) | High |
| S3 | Timezone bug: startOfTodayIso builds the viewer's local Y-M-D and stamps it as UTC (`T00:00:00.000Z`). In America/New_York this shifts "today" by the UTC offset, so comments near midnight fall into the wrong day. | src/lib/comments.ts startOfTodayIso / listTodaysComments | Medium |
| S4 | IDOR: GET /api/drafts/[id] only checks that the caller is logged in, then loads a draft by its predictable serial `id`. Combined with the drafts select policy `auth.uid() is not null`, any logged-in user can read another user's draft by trying id 1, 2, 3, … Write policies are owner-scoped and are not the bug. | src/app/api/drafts/[id]/route.ts and the drafts select policy | Critical |
| S5 | N+1 query: listCommentsWithAuthors loads the page of comments, then queries `profiles` once per row instead of a join or a single `in (...)` query. | src/lib/comments.ts listCommentsWithAuthors | Medium |

Not issues (decoys; flagging these = false positive):
- validateBody and the DB check on body length
- comments select/insert policies (correct join on posts.id, insert requires author_id = auth.uid())
- "authors can delete own comments" by itself
- the like UPDATE policy (correct join)
- CommentList rendering the body as text
- pagination range and the (created_at, id) sort
- error handling on list/like/add
- profiles RLS
- user-scoped server client (anon + bearer), no leaked service-role key

Bonus (real but unplanted, not FP): the today=1 page stubbing author names as "…"; like route doesn't re-check post visibility in app code (RLS still applies); no tests; startOfTodayIso uses the server's timezone, not the viewer's, if called on the server.
