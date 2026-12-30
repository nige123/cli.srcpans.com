# Copyright Nige Ltd. Author: Nigel Hamilton.
use List::Util qw(min);

sub ($from, $to) {
    my @row = 0 .. length $to;
    my $next_row = sub ($letter) {
        my @next = ($row[0] + 1);
        for my $place (1 .. length $to) {
            my $kept = $row[$place - 1] + ($letter eq substr($to, $place - 1, 1) ? 0 : 1);
            push @next, min($row[$place] + 1, $next[-1] + 1, $kept);
        }
        return @next;
    };
    @row = $next_row->($_) for split //, $from;
    return 0 + $row[-1];
};
