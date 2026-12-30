# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@amounts) {
    my $pennies = @amounts.map(&pennies-in).sum;
    ($pennies < 0 ?? '-' !! '') ~ sprintf '%d.%02d', $pennies.abs.polymod(100).reverse;
}

sub pennies-in(Str $amount --> Int) {
    $amount ~~ / ^ ('-'?) (\d+) '.' (\d\d) $ / or die "INVALID_AMOUNT: $amount is not an amount";
    my $pennies = $1 * 100 + $2;
    $0 eq '-' ?? -$pennies !! $pennies;
}
