# Copyright Nige Ltd. Author: Nigel Hamilton.
# The inputs a provider is tried on: the recipe's own cases, and valid
# inputs made from a seed so that any failure can be made again.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Contract;

unit module SRCPANS::Evidence::Cases;

my constant WORDS = ('07', '007', '7', 'A', 'a,b', 'a|b', '', 'π', '🧶', 'Zoë', ' x ', '0');

#| Seeded inputs for a contract whose types can be made up, or none.
sub made-up-inputs($contract, Int :$count = RANDOM-CASES, Int :$seed = RANDOM-SEED --> List) is export {
    return () unless $contract.guarantees;
    my $draw = drawing-from($seed);
    (^$count).map({ $contract.inputs.map({ made-up(.<type>, $draw) }).Array }).eager.List;
}

#| Numbers from a seed by a fixed rule, so every machine draws the same.
sub drawing-from(Int $seed --> Callable) {
    my $state = $seed;
    -> Int $below { $state = ($state * 1103515245 + 12345) +& 0x7fffffff; ($state +> 8) % $below }
}

multi made-up('strings', &draw)          { [WORDS[draw(+WORDS)] xx draw(24)] }
multi made-up('positive-integer', &draw) { 1 + draw(9) }
multi made-up('text', &draw)             { WORDS[draw(+WORDS)] }
