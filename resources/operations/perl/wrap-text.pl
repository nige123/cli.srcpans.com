# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($text, $width) {
    my @lines;
    for my $word (split ' ', $text) {
        if (@lines and length("$lines[-1] $word") <= $width) { $lines[-1] .= " $word" }
        else                                                  { push @lines, $word }
    }
    return \@lines;
};
