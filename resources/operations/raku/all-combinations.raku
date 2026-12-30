# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@items, $count) { @items.combinations($count).map(*.Array).Array }
