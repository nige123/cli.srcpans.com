# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($from, $to) {
    my @row = 0 .. $to.chars;
    @row = next-row(@row, $_, $to) for $from.comb;
    @row.tail;
}

sub next-row(@row, Str $letter, Str $to --> Array) {
    my @next = @row[0] + 1;
    for $to.comb.kv -> $place, $other {
        my $kept = @row[$place] + ($letter eq $other ?? 0 !! 1);
        @next.push(min(@row[$place + 1] + 1, @next[$place] + 1, $kept));
    }
    @next;
}
