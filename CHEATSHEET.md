# Cheat sheet

You describe what you want. Claude writes the code. You check the result and merge it.

1. Give Claude your diagram or brainstorm and ask for a plan. For this step, switch to Fable with high effort: type `/model fable`, then `/effort high`. Use `/effort xhigh` if you want it to think longer. After you approve the plan, type `/model` and switch back to your usual model so the build stays there.
2. Skim the plan. If it matches what you wanted, tell Claude to go ahead.
3. Let Claude build it and try it in the browser. Then ask: what did you check and what passed?
4. Open the PR and look at the Vercel preview.
5. Merge only when the GitHub check is green.
6. If Claude says blocked or denied, stop and ask.

## You don't have to go in a straight line

The steps above are how a feature reaches the live site. Inside a branch, work your way:

- Ask for small tweaks one at a time while you look at localhost. No plan needed.
- Stop half-way: ask Claude to commit and push the branch. Come back later.
- Switch tasks: commit first, then start a new branch from `main`.
- Merge only what works. A merge goes live.

## Also good to know

`/review-stack` checks the change again.

Database changes reach prod automatically when you merge.
