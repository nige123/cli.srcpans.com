# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($date, $months) { Date.new($date).later(:$months).Str }
