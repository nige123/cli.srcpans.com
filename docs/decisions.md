<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Where this departs from the brief, and why

- **Two repositories.** The website is in `web.srcpans.com` and uses the
  installed module like any other customer. (Owner, 30 December 2026.)
- **Internals are `SRCPANS::`**; the public module stays `use srcpans`. (Owner.)
- **Only permissive licences.** Stricter than the brief's per-action rights,
  which still apply on top. (Owner.)
- **Cro templates only.** There is no path for importing Mojolicious
  templates. (Owner.)
- **Approval is a signed Git tag.** The brief asks for no new signing or
  approval system; Git's own does it.
- **Searching never leaves the machine.** `srcpans refresh` fetches the whole
  index instead of sending a query, so there is no remote search to make
  explicit.
- **`iz4 gate` says whether a promise is established.** `iz4 status` says so
  too, but takes several seconds because it also asks 321.
- **The runtime does not run iz4.** It compares the promise's name with the
  lock. `srcpans status` finds a promise that was reworded.
- **Raku normalises text.** Two spellings of the same accented letter become
  one when a string enters Raku, so providers cannot be told apart by it.
