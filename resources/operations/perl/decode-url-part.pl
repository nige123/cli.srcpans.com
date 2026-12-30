# Copyright Nige Ltd. Author: Nigel Hamilton.
use Encode qw(decode encode);

sub ($text) { return decode('UTF-8', encode('UTF-8', $text) =~ s/%([0-9A-Fa-f]{2})/chr hex $1/ger) };
