# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($names) {
    return '' unless @$names;
    my ($prefix, @rest) = @$names;
    for my $name (@rest) { chop $prefix while index($name, $prefix) != 0 }
    return $prefix;
};
