# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) { $text.lc.comb(/ <[\w']>+ /).Bag.hash }
