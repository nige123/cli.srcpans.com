# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($header) { $header.split(/ ';' \s* /, :skip-empty).grep(*.contains('=')).map({ [ .trim.split('=', 2) ] }).Array }
