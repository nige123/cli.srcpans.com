# Copyright Nige Ltd. Author: Nigel Hamilton.
use Encode qw(encode);

sub ($text) { return encode('UTF-8', $text) =~ s/([^A-Za-z0-9_.~-])/sprintf '%%%02X', ord $1/ger };
