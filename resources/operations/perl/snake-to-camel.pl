# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($name) { return $name =~ s/_(.)/\U$1/gr };
