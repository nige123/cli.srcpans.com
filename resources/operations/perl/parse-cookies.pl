# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($header) { return [map { [split /=/, $_, 2] } grep { /=/ } split /;\s*/, $header] };
