<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Respecting the people whose work is reused

Only software under a permissive licence can be an ingredient. The list is in
`lib/SRCPANS/Rights.rakumod`, by SPDX name; adding to it is a person's
decision. The rule is applied to a package and to everything it brings with
it, twice: when the index is built, and again when a project plans.

- `A OR B` is allowed when one arm is permissive, and that arm is the one used.
- `A AND B` is allowed only when both are.
- No licence, an unknown one, or one that changes in an upgrade stops it.

**For the owner to confirm:** Artistic-2.0 and Artistic-1.0-Perl are on the
list. Most of the Raku and Perl worlds use them, and they are commonly counted
as permissive, but some organisations count them separately.

Being allowed to run something is not being allowed to do anything with it.
Fetching, installing, running, inspecting, sending to a model, adapting,
bundling and redistributing are each recorded. Sending source to a model is
recorded as undecided for every package, because their licences do not
mention it, so srcpans holds it.

## Whose work a recipe is

Every recipe of ours says so, in `catalogue/authorship`:

- **New work** is written here from a published rule or a language's own
  library. It is under Apache-2.0, and Nige Ltd owns it.
- **A translation** or an **adaptation** was made from somebody's code. It
  keeps their notice and licence, whole. What was added is under Apache-2.0
  where theirs allows it. Translating something does not by itself
  make anybody an owner, so who owns what was added is written down as
  *resolved* or *unresolved*, with why, and *unresolved* stops a release.

People and machines are recorded apart, in words, by what each did. An AI
coding agent is listed as one and is never called an author.

A released recipe carries `LICENSE`, each licence in full in `LICENSES/`, a
`NOTICE`, a README that credits the original first, and `provenance.json`,
which says all of this for a program and lists every file by its sha256. Licence
texts are copied as they are, with nothing added and no condition of ours.

"Cooked with srcpans" is in those papers and at the top of the code. It is a
true statement and not a condition: take it out if you like. What the
author's licence asks for has to stay. [TRADEMARKS.md](../TRADEMARKS.md) is a
draft of what may be done with the srcpans name.

## How the licences were found

Read from each release on 30 December 2026. Four Raku distributions do not
declare a `license` in their metadata where tools look:

| Distribution | Licence | Where it says so |
|---|---|---|
| Crypt::Random | Artistic-2.0 | its README |
| DateTime::Parse | MIT | its LICENSE file |
| Digest::HMAC | MIT | its LICENSE file |
| NativeLibs | Artistic-2.0 | META6.json, spelt `licence` |

A person should confirm these before a public release. This is a record of
what was read, not legal advice.
