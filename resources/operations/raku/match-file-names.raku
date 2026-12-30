# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@names, $pattern) {
    my $shape = $pattern.comb.map({ $_ eq '*' ?? '.*' !! $_ eq '?' ?? '.' !! "'" ~ .subst('\\', '\\\\').subst("'", "\\'") ~ "'" }).join(' ');
    @names.grep({ .match(/ ^ <$shape> $ /) }).Array;
}
