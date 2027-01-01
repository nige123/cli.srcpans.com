# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($text) {
    my $string  = qr/\x1b[\]PX^_][^\x07\x1b]*(?:\x07|\x1b\\)/;
    my $control = qr/(?:\x1b\[|\x9b)[0-?]*[ -\/]*(?:[\@-~]|\z)/;
    my $other   = qr/\x1b[ -\/]*[0-~]/;
    return $text =~ s/$string|$control|$other//gr;
};
