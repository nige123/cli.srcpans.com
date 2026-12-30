# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@first, @second) {
    my ($in-first, $in-second) = @first.Set, @second.Set;
    [ @first.grep({ $_ ∉ $in-second }).Array, @second.grep({ $_ ∉ $in-first }).Array ];
}
