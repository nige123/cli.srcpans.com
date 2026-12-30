# Copyright Nige Ltd. Author: Nigel Hamilton.
use JSON::PP;

sub ($text) {
    my $value = eval { JSON::PP->new->allow_nonref->decode($text) };
    die 'INVALID_JSON: ' . $@ if $@;
    return $value;
};
