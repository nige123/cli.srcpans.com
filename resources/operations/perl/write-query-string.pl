# Copyright Nige Ltd. Author: Nigel Hamilton.
use Encode qw(encode);

sub ($pairs) { return join '&', map { join '=', map { escaped($_) } @$_ } @$pairs };

sub escaped ($part) { return encode('UTF-8', $part) =~ s/([^A-Za-z0-9_.~-])/sprintf '%%%02X', ord $1/ger }
