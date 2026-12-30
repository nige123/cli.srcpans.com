# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: add-decimals
sub run(@ours, @theirs) {
    my &total = operation('add-decimals');
    my ($our-total, $their-total) = total(@ours), total(@theirs);
    %( ours => $our-total, theirs => $their-total, difference => total([ $our-total, negative($their-total) ]) );
}

sub negative(Str $amount --> Str) { $amount.starts-with('-') ?? $amount.substr(1) !! "-$amount" }
