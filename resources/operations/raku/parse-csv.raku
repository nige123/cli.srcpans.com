# Copyright Nige Ltd. Author: Nigel Hamilton.
grammar CSV {
    token TOP    { [ <record> <end> ]* }
    token record { <!before $> <field>+ % ',' }
    token field  { '"' $<quoted>=[ <-["]> | '""' ]* '"' | $<plain>=<-[",\r\n]>* }
    token end    { \r\n | \n | \r | $ }
}

sub run($text) {
    my $read = CSV.parse($text) // die 'INVALID_CSV: a quoted field is not closed, or a quote is out of place';
    $read<record>.map({ .<field>.map(&words-in).Array }).Array;
}

sub words-in($field --> Str) {
    $field<quoted>.defined ?? $field<quoted>.Str.subst('""', '"', :g) !! $field<plain>.Str;
}
