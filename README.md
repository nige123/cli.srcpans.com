<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
<h1><a href="https://srcpans.com"><picture><source srcset="docs/pictures/wordmark-dark.svg" media="(prefers-color-scheme: dark)"><img src="docs/pictures/wordmark-light.svg" alt="srcpans" width="254"></picture></a></h1>

**Reuse software. Keep control.**

Find tested code across languages. Bring into your codebase just the bit you
need. Decide what goes into your project and what the software is for.

![A terminal session: srcpans opens with its saucepans, finds a tested recipe for batching orders, plans it, tests it, waits for a person to sign the change, then puts it into use.](docs/pictures/srcpans.gif)

## Try it

[Run a recipe in your browser](https://srcpans.com/recipes/batch-orders/try), or
install the command with [Raku](https://raku.org) and zef:

```sh
zef install --/test https://github.com/nige123/cli.srcpans.com.git
srcpans
srcpans find "parse a csv file"
```

## Ask your AI to check srcpans first

```sh
srcpans init     # coding agents here now look before they write
```

Your agent finds, plans and tests. Only a person you named can say yes.

## Why

- **Take only the bit that [iz4](https://iz4.you) you.** Less code, and fewer places for a vulnerability.
- **Swap what is behind it.** Raku, Perl or Python: your code calls one name and does not notice.
- **Respect the authors.** Every ingredient is permissively licensed and credited.
- **Hear about changes.** `srcpans alerts` tells you of known flaws and new versions.

A passing check is about one version on one machine. What you adopt is yours to look after.

## Follow along

- **Watch** or star this repository to hear about new recipes and releases.
- **Browse** the recipes, and ask for one that is missing, at [srcpans.com](https://srcpans.com).
- **Wrote a package?** `srcpans propose pypi:NAME` (or `cpan:`, `zef:`) says where it might fit.
- **Read more**: [using it](docs/using.md), [every command](docs/cli.md), [approving](docs/approving.md), [adding a recipe](docs/adding-a-recipe.md), [rights](docs/rights.md), [the code](SOURCE-MAP.md).

Made by [Nigel Hamilton](https://nigelhamilton.com) and owned by Nige Ltd.
[Apache License 2.0](LICENSE); the name and logo are not part of it ([NOTICE](NOTICE)).
