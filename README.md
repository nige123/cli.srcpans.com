<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# srcpans

```text
      _o_
     [___]==
  ==[_____]
   [_______]==
```

**Reuse software. Keep control.**

Find tested code across languages. Bring into your codebase just the bit you
need. Decide what goes into your project and what the software is for.

```raku
use srcpans;

my &pages = mixin 'page-results', :iz4<every-result.srcpans.com>;
my @pages = pages(@ids, 3);
```

The name `page-results` is yours. Behind it today may be Raku's own `.batch`,
a Python package or code your team wrote. You can change which, and your code
does not notice. Nothing changes until a person you named has approved
exactly that change.

## Ask your AI to check srcpans first

Paste this into your coding assistant:

> Before writing new code or adding a dependency, check srcpans for an existing recipe.
> Show me what it does, where it comes from, what it guarantees and whether it fits this project.
> Ask me before adopting it.

To make it a habit, keep it where your assistant reads its standing
instructions: `srcpans prompt >> AGENTS.md`, or `CLAUDE.md`.

## Why use it

- **You get there quickly.** Your agent finds tested work and pulls in just the
  recipes and ingredients your software needs.
- **Use the bit that iz4 you.** Your [IZ4](https://iz4.you) promise says which
  part you rely on. Bring that part home and leave the rest out: less code,
  and fewer places for a vulnerability.
- **A person stays in the loop.** An agent can propose and test. Only somebody
  you named can approve.
- **Authors are respected.** Only permissively licensed software is used, with
  its credit and notices kept, so company software can use srcpans too.
- **You hear about changes.** `srcpans alerts` says when the original software
  has a known flaw or a new version, even after you have brought the code home.

Caveat emptor: a passing check is about one version on one machine. What you
adopt, and what you bring home, is yours to check and look after.

## Install

From this checkout, with Raku and zef:

```sh
zef install .
srcpans
```

You also need [iz4](https://iz4.you) and Git. `bwrap` is recommended: with it,
code you are trying out has no network and cannot write outside its folder.

For speed, compile it with [Raku++](https://github.com/ash/rakupp) into one
file that starts in about a twentieth of a second and needs no Raku to run:

```sh
tools/build-binary            # makes dist/srcpans
```

It says the same as the Raku version, word for word. When it tries Raku code
for your project it does so in Rakudo, because that is where your project runs.

## Your first recipe

```sh
srcpans find "keep the last short batch" --for raku
srcpans init                                      # coding agents here check srcpans first
iz4 add                                           # one promise, in your own words
srcpans plan batch-orders@1 --for raku --as page-results --promise NAME
srcpans prepare page-results --plan PLAN_ID
srcpans test page-results
srcpans review page-results                       # shows how a reviewer approves
srcpans accept CHANGE_ID
```

Bring an operation home with `srcpans inhouse NAME --to raku`, and go back
with `srcpans rollback CHANGE_ID`. Each is tested, reviewed and approved in
the same way.

## See it work

`tools/demo` tells the whole story in a throwaway project: a Python package
adopted, a careless replacement held, a careful one accepted.

## Recipes and leads

A **recipe** was tested here: it names its provider, its licence, its cases and
when they last passed. A **lead** was not. It names something software often
needs to do and the packages that may do it, as their archives describe them,
and srcpans will not put one into a project. `srcpans find` shows both, apart.
[srcpans.com/browse](https://srcpans.com/browse) has them all, and counts them.

Do you maintain a package? `srcpans propose cpan:Text-CSV_XS` (or `pypi:` or
`zef:`) says which recipes it might belong in. Nothing is published by asking.

## Whose software can be an ingredient

Only permissively licensed software, including everything it brings with it.
Its authors are credited and its notices kept. See [docs/rights.md](docs/rights.md).

## Versions this was checked with

Rakudo 2026.09, zef 1.1.4, iz4 0.48.1, Python 3.12.3, Perl 5.42.0,
more-itertools 11.2.1, Text::CSV 0.022, Text::CSV_XS 1.65, Minion 13.02,
Cro::WebApp 0.10.1, on Linux x86_64.

## Who it belongs to

srcpans is owned by Nige Ltd and made by [Nigel Hamilton](https://nigelhamilton.com).
Nige Ltd keeps the copyright. The code is licensed to you under the
[Apache License 2.0](LICENSE): you may use, change and pass it on, commercially
too, if you keep its notices, include the licence and say what you changed. The
licence does not cover the srcpans name, logo or wordmark. See [NOTICE](NOTICE).

Every ingredient still belongs to the people who wrote it. Cook software with care.

## More

- [docs/cli.md](docs/cli.md): every outcome, exit code and machine form
- [docs/approving.md](docs/approving.md): who may say yes, and how
- [docs/adding-a-recipe.md](docs/adding-a-recipe.md): a new task, recipe, provider, language or archive
- [docs/decisions.md](docs/decisions.md): where this departs from the brief, and why
- [docs/red-runs.md](docs/red-runs.md): each promise test, seen to fail
- [docs/releasing.md](docs/releasing.md): what is left before a release
- [SOURCE-MAP.md](SOURCE-MAP.md): where to go to change a thing
