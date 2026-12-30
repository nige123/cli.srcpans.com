# Copyright Nige Ltd. Author: Nigel Hamilton.
use Math::BigInt;

sub ($text) {
    my $code = uc $text =~ tr/ //dr;
    return JSON::PP::false unless $code =~ /\A[A-Z]{2}[0-9]{2}[A-Z0-9]{11,30}\z/;
    my $digits = (substr($code, 4) . substr($code, 0, 4)) =~ s/([A-Z])/ord($1) - 55/ger;
    return Math::BigInt->new($digits)->bmod(97) == 1 ? JSON::PP::true : JSON::PP::false;
};
