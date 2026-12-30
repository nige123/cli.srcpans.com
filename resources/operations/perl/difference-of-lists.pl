# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($first, $second) {
    my %in_first  = map { $_ => 1 } @$first;
    my %in_second = map { $_ => 1 } @$second;
    return [[grep { !$in_second{$_} } @$first], [grep { !$in_first{$_} } @$second]];
};
