# Copyright Nige Ltd. Author: Nigel Hamilton.
use JSON::PP;

sub ($value) { return JSON::PP->new->canonical->allow_nonref->encode($value) };
