# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@ranges) {
    my @whole;
    for @ranges.sort({ .[0], .[1] }) -> @next {
        my $touches = (@whole and @next[0] <= @whole.tail[1]);
        $touches ?? (@whole.tail[1] max= @next[1]) !! @whole.push([ |@next ]);
    }
    @whole;
}
