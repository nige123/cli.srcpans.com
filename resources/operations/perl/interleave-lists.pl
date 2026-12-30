# Copyright Nige Ltd. Author: Nigel Hamilton.
use List::Util qw(max);

sub ($lists) {
    my $longest = max 0, map { scalar @$_ } @$lists;
    return [map { my $turn = $_; map { $turn < @$_ ? $_->[$turn] : () } @$lists } 0 .. $longest - 1];
};
