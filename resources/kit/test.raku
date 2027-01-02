# Copyright Nige Ltd. Author: Nigel Hamilton.
# INVARIANT %PROMISE%
# Asks %ROUTINE% every question the recipe is checked with.
#
#     raku -Ilib t/cases.rakutest
use v6.d;
use Test;
use JSON::Fast;
use Recipe::%TITLED%;

my @cases = from-json($?FILE.IO.sibling('cases.json').slurp)<cases>.list;
plan +@cases;
is-deeply as-data(%ROUTINE%(|.<inputs>)), as-data(.<expected>), .<id> for @cases;

#| Answers are compared as the JSON they would be written as.
sub as-data($value) { from-json(to-json([$value, ])) }
