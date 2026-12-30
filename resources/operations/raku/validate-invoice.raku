# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: add-decimals
sub run(%invoice) {
    my &total = operation('add-decimals');
    my @faults;
    for %invoice<lines>.kv -> $place, %line {
        my $should-be = total([ %line<price> xx %line<qty> ]);
        @faults.push("line {$place + 1} should be $should-be, not %line<total>") unless $should-be eq %line<total>;
    }
    my $sum = total(%invoice<lines>.map(*<total>).Array);
    @faults.push("the total should be $sum, not %invoice<total>") unless $sum eq %invoice<total>;
    @faults;
}
