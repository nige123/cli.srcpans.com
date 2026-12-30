# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@names) { @names.sort({ $^a.&in-parts cmp $^b.&in-parts }).Array }

#| "file10" is ("file", 10): numbers compare as numbers.
sub in-parts(Str $name --> List) { $name.comb(/ \d+ | \D+ /).map({ / ^ \d / ?? .Int !! $_ }).List }
