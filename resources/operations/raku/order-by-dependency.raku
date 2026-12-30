# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(%needs) {
    my %waiting = %needs.map({ .key => .value.Set });
    my @order;
    while %waiting {
        my @ready = %waiting.keys.grep({ not %waiting{$_} }).sort;
        die 'CIRCLE: each of these waits for another' unless @ready;
        @order.append(@ready);
        %waiting{@ready}:delete;
        %waiting{$_} = %waiting{$_} (-) @ready for %waiting.keys;
    }
    @order;
}
