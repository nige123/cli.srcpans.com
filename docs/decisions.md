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
- **Raku++ for speed, Rakudo for trials.** The command prefers the compiled
  file. A trial of Raku code still runs in Rakudo where it is installed, and
  the record names the Raku that ran it: a fault in one compiler must not be
  put down to somebody's software. (Owner, 30 December 2026.)
- **`tools/build-binary` builds without `--standalone`.** One module loads
  code from the adopter's own project, by a name only known when it runs, and
  that switch refuses it. The tool fails if anything else is left out.
- **Every sentence is in a dictionary.** Commands to type are not sentences,
  and stay where they are used.
- **Rosetta Code is read as a person would read it.** Its `robots.txt` asks
  programs to stay out of its API and search, so only the public list of tasks
  is read, and only a task's name and address are kept.
- **No AI is called by the pipeline.** AI suggested package names and wrote
  drafts, as a person might; archives, cases and people decide. The budget
  for AI in a run is nought.
- **The workbench is a command, and Git is the review.** The website has no
  accounts, so there is nobody it could let publish.
- **Operations are shipped, not fetched.** An index can name an operation and
  never carry one, so nobody who changes an index can run code on a machine.
- **Verified means the cases passed.** Most first operations call a language's
  own library. Third-party packages found by discovery are leads until
  somebody writes an adapter and it passes.
- **Checks in a sandbox share the machine's kernel.** That suits operations
  read by a person first. Unknown native code needs a stronger wall, so
  packages found by discovery are never installed or run.
- **Our style is named and never copied here.** The 321-coding-style skill is
  kept in a private repository with no licence, so a recipe records its name,
  commit and digest. `resources/kit/idioms.md` is ours to publish, and adds
  only what each language does its own way.
- **A review is of bytes.** It names the code's digest, so it lapses when the
  code changes, and nothing says a style was followed without one.
- **The signature covers one digest, which covers every file.** A released
  recipe needed no new kind of statement, so registries that read the old ones
  read these.
- **No image is loaded by a released recipe's papers.** A badge fetched from
  srcpans.com would tell us who read a README.
