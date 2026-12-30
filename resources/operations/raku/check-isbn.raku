# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) {
    my $digits = $text.subst(/ <[\ -]> /, '', :g);
    return False unless $digits ~~ / ^ <[0..9]> ** 13 $ /;
    ($digits.comb Z* (|(|(1, 3) xx 6), 1)).sum %% 10;
}
