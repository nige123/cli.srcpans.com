# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($digits) {
    die 'INVALID_DIGITS: a barcode has twelve digits before its last' unless $digits ~~ / ^ <[0..9]> ** 12 $ /;
    ((10 - ($digits.comb Z* |(1, 3) xx 6).sum % 10) % 10).Str;
}
