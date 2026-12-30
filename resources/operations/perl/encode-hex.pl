# Copyright Nige Ltd. Author: Nigel Hamilton.
use Encode qw(encode);

sub ($text) { return unpack 'H*', encode('UTF-8', $text) };
