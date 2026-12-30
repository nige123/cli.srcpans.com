# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($map) {
    my %names;
    push @{ $names{ $map->{$_} } }, $_ for sort keys %$map;
    return \%names;
};
