# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($text) { return [map { s/[.,;:!?]+$//r } $text =~ m{https?://[^\s<>"()]+}g] };
