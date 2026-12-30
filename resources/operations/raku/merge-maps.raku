# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(%base, %over) { laid-over(%base, %over) }

sub laid-over(%base, %over --> Hash) {
    my %both = %base;
    for %over.kv -> $name, $value {
        my $deeper = ($value ~~ Associative and %base{$name} ~~ Associative);
        %both{$name} = $deeper ?? laid-over(%base{$name}, $value) !! $value;
    }
    %both;
}
