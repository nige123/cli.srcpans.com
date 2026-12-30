# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) {
    $text.subst(/ <|w> \d [ <[\ -]>? \d ] ** 12..18 <|w> /, { covered(~$_) }, :g);
}

sub covered(Str $number --> Str) {
    my $to-hide = $number.comb(/ \d /).elems - 4;
    $number.subst(/ \d /, '*', :x($to-hide));
}
