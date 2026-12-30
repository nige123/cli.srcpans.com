<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Using srcpans

## Install

The one-file srcpans is in the [README](../README.md). It needs Linux x86_64 with
glibc 2.38 or newer (Ubuntu 24.04, Debian 13, Fedora 41), or macOS 11 or newer.
Each file has its sha256 beside it on the
[releases page](https://github.com/nige123/cli.srcpans.com/releases).

With Raku, `zef install srcpans`, or `zef install .` in a checkout. A project that
says `use srcpans` in its own Raku code needs this one.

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

## See the whole story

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

## Versions this was checked with

Rakudo 2026.09, zef 1.1.4, iz4 0.48.1, Python 3.12.3, Perl 5.42.0,
more-itertools 11.2.1, Text::CSV 0.022, Text::CSV_XS 1.65, Minion 13.02,
Cro::WebApp 0.10.1, on Linux x86_64.
