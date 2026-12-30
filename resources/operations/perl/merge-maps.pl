# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($base, $over) { return laid_over($base, $over) };

sub laid_over ($base, $over) {
    my %both = %$base;
    for my $name (keys %$over) {
        my $deeper = ref $over->{$name} eq 'HASH' && ref $base->{$name} eq 'HASH';
        $both{$name} = $deeper ? laid_over($base->{$name}, $over->{$name}) : $over->{$name};
    }
    return \%both;
}
