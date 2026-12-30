# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) {
    my $code = $text.subst(' ', '', :g).uc;
    return False unless $code ~~ / ^ <[A..Z]> ** 2 <[0..9]> ** 2 <[A..Z0..9]> ** 11..30 $ /;
    my $moved = $code.substr(4) ~ $code.substr(0, 4);
    $moved.comb.map({ .parse-base(36) }).join.Int % 97 == 1;
}
