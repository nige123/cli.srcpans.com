# Copyright Nige Ltd. Author: Nigel Hamilton.
use List::Util qw(uniq);

sub ($items) { return [uniq @$items] };
