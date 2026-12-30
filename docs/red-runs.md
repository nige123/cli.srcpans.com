<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Each promise test, seen to fail

`tools/prove-red` breaks a copy of srcpans once for each promise and runs that
promise's test on it, beside the same test on an unbroken copy. A catch
counts only when the unbroken one passes. Run on 30 December 2026: 8 of 8.

| Promise | The break | What the test said |
|---|---|---|
| human-choice | an altered candidate is still accepted | one changed byte of the provider undoes the approval |
| project-intent | the project's own test no longer counts | a recipe that passes its own checks is held by the project's |
| private-stays-private | private projects are counted | the board is exactly the public one |
| respect-authors | an undecided permission is taken as a yes | nor sent to a model while that is undecided |
| honest-evidence | evidence is carried over to a new version | another version has not been checked |
| no-live-replay | an operation that acts on the world is tried | the first candidate is not tried on the world |
| local-use | a call asks the registry first | an operation is approved |
| every-result | the last short page is dropped | they make pages of 3, 3 and 1 |

The first version of this check caught human-choice for the wrong reason, and
missed no-live-replay because two guards stop a live effect and only one was
broken. Both were put right before this was written down.
