# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($state, $moves, $map) {
    for my $move (@$moves) { $state = $map->{$state}{$move} // die "NO_SUCH_MOVE: $state cannot $move\n" }
    return $state;
};
