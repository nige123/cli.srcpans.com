# Copyright Nige Ltd. Author: Nigel Hamilton.
use List::Util qw(min);

sub ($first, $factor, $limit, $count) { return [map { 0 + min($limit, $first * $factor**$_) } 0 .. $count - 1] };
