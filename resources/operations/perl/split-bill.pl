# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($pennies, $people) { return [map { int($pennies / $people) + ($_ < $pennies % $people ? 1 : 0) } 0 .. $people - 1] };
