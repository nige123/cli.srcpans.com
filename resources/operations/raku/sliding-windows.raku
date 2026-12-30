# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@items, $size) { @items.rotor($size => 1 - $size).map(*.Array).Array }
