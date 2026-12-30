# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) { $text.NFD.grep({ .uniprop ne 'Mn' }).map(*.chr).join }
