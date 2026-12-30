<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# srcpans

**Cook software with care**

Find tested recipes across languages. See what fits your project and decide
what goes into your code.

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

> Before writing new code, check srcpans for existing recipes and ingredients that could solve the problem. Look across programming languages. Respect software licences, preserve our IZ4 promises and explain what can be reused, what needs to be written and what requires my approval. Ask before introducing new dependencies.

To make it a habit, keep it where your assistant reads its standing
instructions: `srcpans prompt >> AGENTS.md`, or `CLAUDE.md`.

## Care

- Care for the people who use the software.
- Care for the authors whose work is reused.
- Care for the developers who maintain it.
- Care for the original human intention behind it.

[IZ4](https://iz4.you) makes that care explicit, persistent and testable.

## Install

From this checkout, with Raku and zef:

```sh
zef install .
srcpans
```

You also need [iz4](https://iz4.you) and Git. `bwrap` is recommended: with it,
code you are trying out has no network and cannot write outside its folder.

## Your first recipe

```sh
srcpans find "keep the last short batch" --for raku
srcpans init                                      # if the project has no IZ4 yet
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

## Whose software can be an ingredient

Only permissively licensed software, including everything it brings with it.
Its authors are credited and its notices kept. See [docs/rights.md](docs/rights.md).

## Versions this was checked with

Rakudo 2026.09, zef 1.1.4, iz4 0.48.1, Python 3.12.3, Perl 5.42.0,
more-itertools 11.2.1, Text::CSV 0.022, Text::CSV_XS 1.65, Minion 13.02,
Cro::WebApp 0.10.1, on Linux x86_64.

## More

- [docs/cli.md](docs/cli.md): every outcome, exit code and machine form
- [docs/approving.md](docs/approving.md): who may say yes, and how
- [docs/adding-a-recipe.md](docs/adding-a-recipe.md): a new recipe, provider or language
- [docs/decisions.md](docs/decisions.md): where this departs from the brief, and why
- [docs/red-runs.md](docs/red-runs.md): each promise test, seen to fail
- [docs/releasing.md](docs/releasing.md): what is left before a release
- [SOURCE-MAP.md](SOURCE-MAP.md): where to go to change a thing
