# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($last) {
    my ($before, $number) = $last =~ /^(.*?)(\d+)$/ or die "NO_NUMBER: there is no number at the end\n";
    return $before . sprintf '%0*d', length $number, $number + 1;
};
