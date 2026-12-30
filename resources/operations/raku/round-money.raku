# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($amount) {
    die "INVALID_AMOUNT: $amount is not an amount" unless $amount ~~ / ^ '-'? \d+ ['.' \d+]? $ /;
    my $exact   = $amount.Rat.abs * 100;
    my $pennies = $exact.floor;
    my $over    = $exact - $pennies;
    $pennies++ if $over > 1/2 or ($over == 1/2 and not $pennies %% 2);
    my $minus = ($amount.starts-with('-') and $pennies) ?? '-' !! '';
    $minus ~ sprintf '%d.%02d', $pennies div 100, $pennies mod 100;
}
