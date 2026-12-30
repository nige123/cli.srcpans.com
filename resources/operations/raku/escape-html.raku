# Copyright Nige Ltd. Author: Nigel Hamilton.
my constant SAFE = %( '&' => '&amp;', '<' => '&lt;', '>' => '&gt;', '"' => '&quot;', "'" => '&#39;' );

sub run($text) { $text.subst(/ <[&<>"']> /, { SAFE{~$_} }, :g) }
