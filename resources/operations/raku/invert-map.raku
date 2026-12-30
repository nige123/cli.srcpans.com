# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(%map) { %map.keys.sort.classify({ %map{$_} }).Hash }
