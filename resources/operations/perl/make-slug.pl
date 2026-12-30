# Copyright Nige Ltd. Author: Nigel Hamilton.
use Unicode::Normalize qw(NFD);

sub ($title) { return join '-', lc(NFD($title) =~ s/\p{Mn}//gr) =~ /[a-z0-9]+/g };
