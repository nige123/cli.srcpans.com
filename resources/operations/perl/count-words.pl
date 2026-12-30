# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($text) {
    my %times;
    $times{$_}++ for lc($text) =~ /[\w']+/g;
    return \%times;
};
