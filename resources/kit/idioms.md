<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# What each language does its own way

The rules are the 321-coding-style skill's. These are only the places where a
language has a settled habit of its own, and the habit wins.

## Raku

- `kebab-case`, and a question ends up as `is-`, `has-` or `may-`.
- One routine called `run`. It refuses by dying with a code: `INVALID_DATE: why`.
- Say a type where it catches a mistake, not on every line.

## Perl

- `snake_case`, signatures, and `use v5.36` is already on.
- The file begins with the one nameless `sub (...)`. Helpers follow it.
- Return a reference. A number is a number: `0 + $x`, never a string of digits.

## Python

- PEP 8: `snake_case`, four spaces, two blank lines between functions.
- One function called `run`. It refuses with `ValueError("INVALID_DATE: why")`.
- The standard library only. A comprehension while it reads aloud, then a loop.

## JavaScript

- `camelCase`, `const` unless it changes, `===` always.
- One function called `run`. It refuses with `new Error("INVALID_DATE: why")`.
- Nothing from npm and nothing of Node's own: the code runs anywhere.
