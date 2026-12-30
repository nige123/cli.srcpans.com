# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($number) {
    my $digits = $number.subst(' ', '', :g);
    return False unless $digits ~~ / ^ <[0..9]>+ $ /;
    my @doubled = $digits.flip.comb.kv.map(-> $place, $digit { $place %% 2 ?? $digit !! ($digit * 2).comb.sum });
    @doubled.sum %% 10;
}
