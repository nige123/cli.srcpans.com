# Copyright Nige Ltd. Author: Nigel Hamilton.
use Math::BigFloat;

sub ($amount) {
    die "INVALID_AMOUNT: $amount is not an amount\n" unless $amount =~ /^-?\d+(\.\d+)?$/;
    return Math::BigFloat->new($amount)->bfround(-2, 'even')->bstr;
};
