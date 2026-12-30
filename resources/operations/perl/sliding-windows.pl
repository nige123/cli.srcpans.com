# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($items, $size) { return [map { [@$items[$_ .. $_ + $size - 1]] } 0 .. @$items - $size] };
