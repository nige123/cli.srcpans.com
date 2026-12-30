# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($items) {
    my %times;
    $times{$_}++ for @$items;
    return \%times;
};
