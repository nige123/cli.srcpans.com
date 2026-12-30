# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) {
    my $code = $text.uc.comb(/ \S /).join;
    $code ~~ / ^ (<[A..Z]> ** 1..2 <[0..9]> <[A..Z0..9]>?) (<[0..9]> <[A..Z]> ** 2) $ / or die 'INVALID_POSTCODE: that is not the shape of a postcode';
    "$0 $1";
}
