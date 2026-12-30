# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($state, @moves, %map) {
    my $now = $state;
    $now = %map{$now}{$_} // die "NO_SUCH_MOVE: $now cannot $_" for @moves;
    $now;
}
