# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) { $text.lines.map({ [ .split("\t") ] }).Array }
