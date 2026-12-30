# Copyright Nige Ltd. Author: Nigel Hamilton.
use JSON::Fast;

sub run($value) { to-json($value, :sorted-keys, :!pretty) }
