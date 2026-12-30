# Copyright Nige Ltd. Author: Nigel Hamilton.
use Math::BigInt;

sub ($amounts) {
    my $pennies = Math::BigInt->new(0);
    for my $amount (@$amounts) {
        die "INVALID_AMOUNT: $amount is not an amount\n" unless $amount =~ /^-?\d+\.\d\d$/;
        $pennies->badd($amount =~ tr/.//dr);
    }
    my $digits = sprintf '%03s', $pennies->copy->babs->bstr;
    return ($pennies->is_neg ? '-' : '') . substr($digits, 0, -2) . '.' . substr($digits, -2);
};
