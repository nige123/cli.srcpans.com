# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($pennies, $people) { (^$people).map({ $pennies div $people + ($_ < $pennies % $people ?? 1 !! 0) }).Array }
