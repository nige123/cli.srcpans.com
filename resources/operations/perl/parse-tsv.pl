# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($text) { return [map { [split /\t/, $_, -1] } split /\n/, $text] };
