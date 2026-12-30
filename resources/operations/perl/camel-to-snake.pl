# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($name) { return lc $name =~ s/(?<=[a-z0-9])(?=[A-Z])|(?<=[A-Z])(?=[A-Z][a-z])/_/gr };
