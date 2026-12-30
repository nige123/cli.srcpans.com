# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($first, $factor, $limit, $count) { (^$count).map({ min($limit, $first * $factor ** $_) }).Array }
