# Copyright Nige Ltd. Author: Nigel Hamilton.
use List::Util qw(max);

sub ($ranges) {
    my @whole;
    for my $next (sort { $a->[0] <=> $b->[0] } @$ranges) {
        if (@whole and $next->[0] <= $whole[-1][1]) { $whole[-1][1] = max($whole[-1][1], $next->[1]) }
        else                                        { push @whole, [@$next] }
    }
    return \@whole;
};
