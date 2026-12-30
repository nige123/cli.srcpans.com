# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($needs) {
    my %waiting = map { $_ => [@{ $needs->{$_} }] } keys %$needs;
    my (@order, %done);
    while (%waiting) {
        my @ready = sort grep { !grep { !$done{$_} } @{ $waiting{$_} } } keys %waiting;
        die "CIRCLE: each of these waits for another\n" unless @ready;
        push @order, @ready;
        $done{$_} = 1 for @ready;
        delete @waiting{@ready};
    }
    return \@order;
};
