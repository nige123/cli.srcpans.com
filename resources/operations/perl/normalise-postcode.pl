# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($text) {
    my $code = uc $text =~ s/\s//gr;
    $code =~ /\A([A-Z]{1,2}[0-9][A-Z0-9]?)([0-9][A-Z]{2})\z/ or die "INVALID_POSTCODE: that is not the shape of a postcode\n";
    return "$1 $2";
};
