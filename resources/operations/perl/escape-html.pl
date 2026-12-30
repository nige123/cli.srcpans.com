# Copyright Nige Ltd. Author: Nigel Hamilton.
my %safe = ('&' => '&amp;', '<' => '&lt;', '>' => '&gt;', '"' => '&quot;', "'" => '&#39;');

sub ($text) { return $text =~ s/([&<>"'])/$safe{$1}/gr };
