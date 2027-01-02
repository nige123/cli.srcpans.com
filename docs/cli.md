<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# The command, for programs

`--json` gives one document on stdout. `--brief`, or `SRCPANS_BRIEF=1`, gives
one record a line. Asking for both is a mistake. Trouble is one line on
stderr, except with `--json`, where it is the document. Nothing ever asks a
question: a missing answer is an outcome that names it.

Every document has `schema`, `ok`, `code`, `message` and `project_changed`,
and usually `next`: a named action with typed fields. It is a description,
never text to run.

## Exit codes

| Exit | Meaning | Codes |
|---:|---|---|
| 0 | done | `FOUND` `SHOWN` `PLANNED` `PREPARED` `TESTED` `REVIEW_READY` `ACCEPTED` `STATUS_OK` `INITIALISED` `ROLLBACK_READY` `RETIRABLE` `EXPORTED` `REFRESHED` `UPDATED` `REVIEWED` `NO_ALERTS` `ALERTS_FOUND` `PROPOSED` `ALREADY_HERE` `POLICY_MET` `REPORTED` `SOURCE_READ` `PORT_STARTED` `PORT_READY` `CONTRIBUTION_MADE` `MAY_LEAVE` `EVIDENCE_MADE` `VERIFIED` `USES_FOUND` `BASELINE_PASSES` `KIT_WRITTEN` |
| 1 | a tool or an input is wrong | `INVALID_ARGUMENT` `INVALID_DOCUMENT` `TOOL_UNAVAILABLE` `UNSUPPORTED_CONTRACT` `UNKNOWN_RECIPE` `UNKNOWN_BINDING` `UNKNOWN_CHANGE` `INTERNAL_ERROR` |
| 2 | a person decides something first | `IZ4_REQUIRED` `PROMISE_REQUIRED` `TEST_REQUIRED` `PROMISE_EXPLORING` `REVIEW_REQUIRED` `POLICY_REVIEW_REQUIRED` `CHOICE_REQUIRED` `PORT_UNFINISHED` `TESTED_LIMITED` `REVIEW_LIMITED` `BASELINE_FAILS` |
| 3 | a check or a rule says no | `IZ4_INVALID` `RIGHTS_UNCLEARED` `PROMISE_FAILED` `STALE_REVIEW` `PROMISE_MISMATCH` `PROVIDER_CHANGED` `LIVE_EFFECT` `RUNTIME_STILL_NEEDED` `INVALID_COMPOSITION` `AUTHORITY_INVALID` `FLAW_FOUND` `POLICY_DENIED` `RELEASE_REVOKED` `NOT_SIGNED_IN` `NOT_ALLOWED` `WOULD_DISCLOSE` `EVIDENCE_INVALID` `EVIDENCE_UNTRUSTED` `KIT_CHANGED` |
| 4 | not known | `UNASSESSED` `RUNTIME_MISSING` `NO_TARGET_MIX` `ARTEFACT_MISSING` `ADAPTER_FAILED` `SOURCE_UNAVAILABLE` `BUDGET_SPENT` `EVIDENCE_MISSING` |

`mixin` throws `X::SRCPANS`, whose `.code` is one of these.

## The record `--brief` gives

- `find`: recipe, `language=standing` joined by commas, title.
- `prompt`: the prompt alone.
- `propose`: capability, `recipe` or `lead`, why.
- everything else: code, operation or recipe, change or plan ID, message.

A field is added at the end, never moved.

## Reviewing dependencies

`srcpans deps review` reads `META6.json` or `package.json` (with a
`package-lock.json` of version 2 or 3) and the code beside it. It runs
nothing, asks no server and changes nothing. Each of `findings` has an
`advice`:

| Advice | Means |
|---|---|
| `reuse` | a recipe tested here does this, and adds nothing |
| `adopt` | the language now does this itself |
| `combine` | another package here does the same job |
| `look` | nothing seen uses it, which is a question and not proof |
| `unknown` | it cannot tell |
| `keep` | it has a reason to stay, and `why` says what |

`mind` is what would be different, `here` what is true of this project alone, `verify` what to check first, `effort` how
many places would change, and `brings` how many other packages come with it,
or null when there is no lock to count from. `unknown` lists what the whole
review could not see. Anything to do with security is always `keep`.

`--export FILE` writes a copy to share, as `.md`, `.html` or `.json`. It names
only packages on srcpans's own public lists, and gives no project, file,
version or count. Read it before you send it: srcpans sends it to nobody.

## For a coding agent

`srcpans solve "parse a csv file" --for python --json` goes from a problem to
code in one answer. `found` says how good the news is: `recipe` has tested
code in that language, `elsewhere` has it in another, `leads` names packages
nobody here has tested, and `nothing` is that. `snippet` is the code; `uses`,
`by`, `licence`, `checks`, `checked` and `gaps` say what it stands on. `adds` is
the software a project would gain, or empty when the code comes with the
language: then an agent uses it without asking. `tell`
is one line for the person: only what was counted, and no time saved, because
nobody has measured it.

`srcpans mcp` gives the same over the Model Context Protocol, one JSON message
a line on stdin and stdout. It has two tools, `solve` and `alerts`. Both only
look: planning, adopting and approving stay with the command and a person.

`srcpans init` adds both to a repository: the instructions in `AGENTS.md`, and
an entry in `.mcp.json`. The agent's own program asks before it starts a tool
a repository names. By hand, for Claude Code: `claude mcp add srcpans -- srcpans mcp`.

## Alerts in a build

`srcpans alerts` exits 3 when software in use, or software your own code
replaced, has a known flaw; 4 when it could not find out. Each operation in
`operations` has a `standing`: `flaw`, `withdrawn`, `new-version`, `clear`,
`versions-only` (nobody lists flaws for that kind of package), `not-watched`
or `not-checked`. Only `clear` means flaws were looked for and none is known.

## Bringing one function home

`srcpans inhouse NAME --to raku --from OWNER/REPO@COMMIT:PATH#FUNCTION` finds
one function at one commit on GitHub. It stops unless the repository carries,
at that commit, the licence srcpans recorded, and the licence allows adapting.
Its text is printed in a terminal; into a pipe it is printed only when somebody
has recorded that the source may go to an AI. That is a reminder to the caller,
and cannot stop a program that reads GitHub for itself.

Write your own version, then give the same command `--candidate FILE`. The lock
keeps the repository, commit, path, function, lines and digest, and the
author's notice goes at the top of your file. Test, review and accept follow as
always, and the candidate is compared with what was in use.

## Giving one back

    srcpans contribute order-batches --into ../to-give --module Orders::Batches
    srcpans contribute check ../to-give

The first writes a folder with the code, its licence and notices, and
`CONTRIBUTION.json`: the public recipe it is for, what it was made from and how
many of the recipe's own checks passed. Your promise, your tests, your project's
name and what you used before are left out. It stops with `WOULD_DISCLOSE`, and
writes nothing, if a line holds a name of yours, a secret, an email address or
a place inside your organisation. No such look finds everything, so read it.

A listed reviewer then signs that exact copy. That is a different signature from
the one that puts a change into use. `check` answers `MAY_LEAVE` only while
nothing in the folder has changed. srcpans never sends it: a person does.

## An organisation's own registry

An organisation can run a private registry of the releases its people have
approved. Only `registry`, `find` and `solve` ever speak to it, only when
`SRCPANS_REGISTRY` is set, and never with `--offline`. Everything else, and
your software when it runs, works without it.

- `registry status`: who you are there, and which policy is in force.
- `registry propose RECIPE --for LANGUAGE`: puts a tested recipe to a person.
- `registry propose NAME`: puts an operation whose code is your own to a person,
  with the code whole. Your promise and its tests are not sent.
- `registry take RELEASE --as NAME --promise PROMISE`: lays out an approved
  release that holds code, to test, review and accept here.
- `registry check`: for a build. Exits 0 when everything in use is approved, 2
  when a person has still to look, 3 when it is revoked or the policy forbids
  it, and 4 when the registry gave no answer.
- `registry news`: what your registry has heard about the software behind what
  this project uses. Exits 0 with no news and everything watched, 3 when
  something is known to affect it, and 4 when nobody can say yet.
- `registry usage`: shows all it would say: each operation, its recipe, its
  promises' names and digests, and whether the project's own tests held just
  now. No code, path or other dependency is in it, and it goes only with
  `--send`. `--compared exact` says how your promise compares with the
  recipe's; unsaid, it is `unconfirmed`.

`find` and `solve` fetch the registry's whole list, so it never learns what was
asked. What it approved comes first, as `approved`; if it did not answer,
`registry` says so. The key is never an argument, goes only over https (or to
this machine), and does not follow a redirect.

## Settings

| Name | Does |
|---|---|
| `SRCPANS_HOME` | where plans, trials and kept releases live; `~/.local/share/srcpans` |
| `SRCPANS_PROJECT` | the project `mixin` reads, when it is not above the current folder |
| `SRCPANS_CATALOGUE` | another index to read |
| `SRCPANS_REVIEWERS` | the list of people who may approve |
| `SRCPANS_REGISTRY` | the address of your organisation's own registry |
| `SRCPANS_REGISTRY_KEY` | your key to it |
| `SRCPANS_REGISTRY_KEY_FILE` | or a file that holds it, readable by you alone; `~/.config/srcpans/registry-key` |
| `SRCPANS_SOURCE_FROM` | a folder to read `--from` out of, as OWNER/REPO/COMMIT/PATH, in place of GitHub |
| `SRCPANS_GATE_SECONDS` | a shorter wait for linked tests |
| `SRCPANS_COLOR`, `NO_COLOR`, `SRCPANS_MOTION=0` | how it looks, and whether it moves |

## What is ours and what is iz4's

An exploring promise may be planned, prepared and tested against. Changing
what is in use needs an established one, a passing linked test and an
approval. That is srcpans' rule; iz4's own meaning of exploring is unchanged.

## A small recipe that touches none of your promises

Wrapping text or comparing two versions may serve no promise of yours. For a
recipe that only works out an answer, `srcpans plan RECIPE ... --promise recipe`
keeps the recipe's own promise instead. Its checks must pass, every linked test
of yours must still pass with it in, and a person still signs the change. The
lock says `"rests_on": "recipe"`, so it never looks like a promise you made. A
recipe that acts on the world cannot rest on its own.

## Tests that failed before

srcpans compares every failing linked test with your project as it was, for any
recipe, in any language iz4 runs. It runs each one alone, twice without the
change and once with it, and compares the exit code and everything it printed.
Only times, made-up names and the folder's own path are left out. Then:

| What it finds | What happens |
|---|---|
| it passes without the change, or a new check fails | `PROMISE_FAILED`: the change is held |
| it does not fail the same way each time, or cannot be run to its end | `UNASSESSED`: held |
| it fails the same way, but names the operation or its code | `UNASSESSED`: held |
| it fails the same way all three times | `TESTED_LIMITED`, then `REVIEW_LIMITED`: a person decides |

A test that names the promise the change must keep always has to pass, and so do
the recipe's own checks. `LIMITED` is never told as a pass, and exits 2.

The review lists those failures and what a yes covers: this change only, at this
commit. The reviewer signs that line too, or the change is not accepted. The
decision keeps the commit, each failure, and a digest of the comparison. It
does not say your project works, and it changes nothing iz4 asks for: iz4 still
holds a commit when a test for an established promise fails.

`srcpans baseline` shows which linked tests fail already, and why, before you
try anything. Your tests run on a copy, with no network and an empty `/tmp`.

## When your tests take a while

srcpans waits three minutes for your linked tests. Where yours take longer, say
so once in your clone, in seconds and up to two hours:

```sh
git config srcpans.testSeconds 1800
```

They are run as `git config iz4.checkCmd` says, if you have set it.
