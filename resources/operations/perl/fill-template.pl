# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($template, $values) {
    return $template =~ s/\{(\w+)\}/$values->{$1} \/\/ die "MISSING_VALUE: nothing was given for $1\n"/ger;
};
