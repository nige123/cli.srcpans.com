# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($date) { sprintf '%d-W%02d', Date.new($date).week }
