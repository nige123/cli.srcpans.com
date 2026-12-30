# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) { $text.subst(/ "\r\n" | "\r" /, "\n", :g) }
