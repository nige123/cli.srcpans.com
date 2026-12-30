# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($text) { return $text =~ s/\b(\d(?:[ -]?\d){12,18})\b/covered($1)/ger };

sub covered ($number) { return $number =~ s/\d(?=(?:\D*\d){4})/*/gr }
