<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
<h1><a href="https://srcpans.com"><picture><source srcset="https://raw.githubusercontent.com/nige123/cli.srcpans.com/main/docs/pictures/wordmark-dark.svg" media="(prefers-color-scheme: dark)"><img src="https://raw.githubusercontent.com/nige123/cli.srcpans.com/main/docs/pictures/wordmark-light.svg" alt="srcpans" width="254"></picture></a></h1>

**Reuse software. Keep control.**

Find tested code across languages. Bring into your codebase just the bit you
need. Decide what goes into your project and what the software is for.

![A terminal session: srcpans opens with its saucepans, finds a tested recipe for batching orders, plans it, tests it, waits for a person to sign the change, then puts it into use.](https://raw.githubusercontent.com/nige123/cli.srcpans.com/main/docs/pictures/srcpans.gif)

## Try it

```sh
curl -fL -o srcpans https://github.com/nige123/cli.srcpans.com/releases/latest/download/srcpans-linux-x86_64
chmod +x srcpans
./srcpans
```

One file is all it takes to look. To bring a recipe into a project you also need
[iz4](https://iz4.you), which holds what the project promises. On a Mac, end the address with
`srcpans-macos-universal`. Put it on your `PATH`, and `srcpans update` keeps it current.

Have [Raku](https://raku.org)? `zef install srcpans`. Or just
[run a recipe in your browser](https://srcpans.com/recipes/batch-orders/try).

## Ask your AI to check srcpans first

```sh
srcpans init     # coding agents here now look before they write, over MCP too
```

Your agent finds, plans and tests. Only a person you named can say yes.

## Your language does not have it? Make it

```sh
srcpans port divide-evenly --from more-itertools/more-itertools@v11.2.1:more_itertools/more.py#divide
```

It fetches the one function you need, only if its licence allows it, and keeps the
author's name on it. Write yours in Raku, Perl, Python or JavaScript, and `srcpans port check`
tries it beside the original.

## Review your dependencies

```sh
srcpans deps review
```

Which still earn their place, and which does your language now do itself? For Raku
and npm projects. It reads files on your machine, runs nothing and sends nothing.

## Why

- **Take only the bit that [iz4](https://iz4.you) you.** Less code, and fewer places for a vulnerability.
- **Swap what is behind it.** Raku, Perl or Python: your code calls one name and does not notice.
- **Respect the authors.** Every ingredient is permissively licensed and credited.
- **Hear about changes.** `srcpans alerts` tells you of known flaws and new versions.

A passing check is about one version on one machine. What you adopt is yours to look after.

## Say where it came from

If you like. Nothing asks you to:

```md
[Cooked with srcpans](https://srcpans.com/recipes/make-slug)
```

`srcpans release write make-slug --for python --into ../make-slug` gives you a recipe as a
package of its own, with its tests, its licences and its credits. It needs nothing from us to run.

## Follow along

- **Watch** or star this repository to hear about new recipes and releases.
- **Browse** the recipes, and ask for one that is missing, at [srcpans.com](https://srcpans.com).
- **More than one team?** Approve once and share it through a private registry, like ours at [registry.srcpans.com](https://registry.srcpans.com) (by invitation).
- **Wrote a package?** `srcpans propose pypi:NAME` (or `cpan:`, `zef:`) says where it might fit.
- **Read more**: [using it](https://github.com/nige123/cli.srcpans.com/blob/main/docs/using.md), [every command](https://github.com/nige123/cli.srcpans.com/blob/main/docs/cli.md), [approving](https://github.com/nige123/cli.srcpans.com/blob/main/docs/approving.md), [adding a recipe](https://github.com/nige123/cli.srcpans.com/blob/main/docs/adding-a-recipe.md), [rights](https://github.com/nige123/cli.srcpans.com/blob/main/docs/rights.md), [the code](https://github.com/nige123/cli.srcpans.com/blob/main/SOURCE-MAP.md).

Made by [Nigel Hamilton](https://nigelhamilton.com) and owned by Nige Ltd.
[Apache License 2.0](https://github.com/nige123/cli.srcpans.com/blob/main/LICENSE); the name and logo are not part of it ([NOTICE](https://github.com/nige123/cli.srcpans.com/blob/main/NOTICE), and a [draft policy](https://github.com/nige123/cli.srcpans.com/blob/main/TRADEMARKS.md)).
