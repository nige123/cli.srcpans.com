# Copyright Nige Ltd. Author: Nigel Hamilton.
grammar Sum {
    rule TOP     { ^ <expression> $ }
    rule expression { <term>+ % $<sign>=<[+-]> }
    rule term    { <factor>+ % '*' }
    rule factor  { <number> | '(' <expression> ')' }
    token number { \d+ }
}

sub run($sum) {
    my $read = Sum.parse($sum.trim) // die 'INVALID_SUM: that is not a sum';
    value-of($read<expression>);
}

sub value-of($expression --> Int) {
    my @terms = $expression<term>.map({ [*] .<factor>.map(&factor-value) });
    my @signs = '+', |$expression<sign>.map(~*);
    (@signs Z @terms).map(-> ($sign, $term) { $sign eq '-' ?? -$term !! $term }).sum;
}

sub factor-value($factor --> Int) { $factor<number> ?? $factor<number>.Int !! value-of($factor<expression>) }
