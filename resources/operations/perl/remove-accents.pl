# Copyright Nige Ltd. Author: Nigel Hamilton.
use Unicode::Normalize qw(NFD NFC);

sub ($text) { return NFC(NFD($text) =~ s/\p{Mn}//gr) };
