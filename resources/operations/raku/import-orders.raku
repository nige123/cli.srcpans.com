# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: parse-csv
sub run($text) {
    my @rows = operation('parse-csv')($text).skip;
    my (@orders, @faults, %seen);
    for @rows.kv -> $place, ($id, $quantity) {
        my $fault = fault-in($id, $quantity, %seen);
        $fault ?? @faults.push("row {$place + 2}: $fault") !! @orders.push(%( :$id, qty => $quantity.Int ));
        %seen{$id} = True;
    }
    %( :@orders, :@faults );
}

sub fault-in($id, $quantity, %seen --> Str) {
    return "$id is there twice" if %seen{$id};
    $quantity ~~ / ^ \d+ $ / ?? '' !! "$quantity is not a quantity";
}
