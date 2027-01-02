# Copyright Nige Ltd. Author: Nigel Hamilton.
# INVARIANT %PROMISE%
# Asks %ROUTINE% every question the recipe is checked with.
#
#     prove -l t
use v5.36;
use Test::More;
use FindBin;
use JSON::PP;
use Recipe::%TITLED% '%ROUTINE%';

my $json = JSON::PP->new->utf8->canonical->allow_nonref;
open my $file, '<:raw', "$FindBin::Bin/cases.json" or die "cases.json: $!";
my $cases = $json->decode(do { local $/; <$file> })->{cases};
for my $case (@$cases) {
    my $answer = %ROUTINE%(@{ $case->{inputs} });
    is $json->encode($answer), $json->encode($case->{expected}), $case->{id};
}
done_testing;
