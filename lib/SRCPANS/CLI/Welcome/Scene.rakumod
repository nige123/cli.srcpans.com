# Copyright Nige Ltd. Author: Nigel Hamilton.
# The opening scene: bits of ingredients fall like a curtain into the
# language pans, then the pans share them.  Each frame is worked out from
# its number alone, so a test can look at any moment of it.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::CLI::Dress;

unit module SRCPANS::CLI::Welcome::Scene;

constant SCENE-WIDTH  is export = 70;
constant SCENE-HEIGHT is export = 11;            # eight rows of air, then the pans
constant FALLING      is export = 34;            # frames of curtain
constant SHARING      is export = 40;            # frames of passing round
constant LAST-FRAME   is export = FALLING + SHARING;

my constant PAN-WIDTH = 14;
my constant RIM       = 8;                       # the row the pans begin on
my constant TRAIL     = 5;
my constant STRANDS   = 5;                       # above each pan
my constant FLIGHT    = 10;                      # frames an ingredient is in the air

#| The bits that fall: pieces of real recipes, a character at a time.
my constant BITS = <batch parse 007 chunk csv {…} queue render :: [] once page "" test && map 3+3+1 safe ;>;

#| What is passed round, from one pan to another.  Each leaves in turn.
my constant GIFTS = (
    { from => 1, to => 0, bit => 'csv'    },
    { from => 2, to => 0, bit => 'batch'  },
    { from => 0, to => 3, bit => '007'    },
    { from => 0, to => 4, bit => 'page'   },
    { from => 1, to => 2, bit => 'queue'  },
    { from => 4, to => 1, bit => 'test'   },
);

#| One frame: rows of cells, each a character and a colour (0 is none).
sub frame(Int $number --> List) is export {
    my @rows = [[' ', 0] xx SCENE-WIDTH] xx SCENE-HEIGHT;
    draw-curtain(@rows, $number) if $number < FALLING + TRAIL;
    draw-pans(@rows);
    draw-gifts(@rows, $number - FALLING) if $number >= FALLING;
    @rows.List;
}

#| Columns above each pan, each falling at its own time and in its colour.
sub draw-curtain(@rows, Int $number) {
    for ^PANS.elems X ^STRANDS -> ($pan, $strand) {
        my $column = pan-left($pan) + 3 + $strand * 2 - $strand % 2;
        my $head   = $number - ($strand * 7 + $pan * 5) % 17;
        draw-strand(@rows, $column, $head, enamel-of($pan), bit-at($pan * 5 + $strand));
        draw-strand(@rows, $column, $head - RIM - TRAIL, enamel-of($pan), bit-at($pan * 3 + $strand + 7));
    }
}

sub bit-at(Int $turn --> Str) { BITS[$turn % BITS.elems] }

#| The head is bright and its trail fades, until the pan takes it.
sub draw-strand(@rows, Int $column, Int $head, Int $enamel, Str $bit) {
    for ^TRAIL -> $behind {
        my $row = $head - $behind;
        next unless 0 <= $row < RIM;
        my $letter = $bit.comb[$row % $bit.chars];
        @rows[$row][$column] = [$letter, $behind == 0 ?? 231 !! $behind < 3 ?? $enamel !! 240];
    }
}

sub draw-pans(@rows) {
    for PANS.kv -> $i, $language {
        my $name  = %LANGUAGE-NAMES{$language};
        my $inner = PAN-WIDTH - 4;
        my $left  = ($inner - $name.chars) div 2;
        write-at(@rows, RIM,     pan-left($i) + 1, '╭' ~ '─' x $inner ~ '╮', %ENAMEL{$language});
        write-at(@rows, RIM + 1, pan-left($i),     '╺┥' ~ ' ' x $left ~ $name ~ ' ' x ($inner - $left - $name.chars) ~ '┝╸', %ENAMEL{$language});
        write-at(@rows, RIM + 2, pan-left($i) + 1, '╰' ~ '─' x $inner ~ '╯', %ENAMEL{$language});
    }
}

#| Each gift rises from one pan and lands in another, along an arc.
sub draw-gifts(@rows, Int $since) {
    for GIFTS.kv -> $turn, %gift {
        my $time = $since - $turn * 5;
        next unless 0 <= $time <= FLIGHT;
        my $share  = $time / FLIGHT;
        my $start  = middle-of(%gift<from>);
        my $column = $start + (middle-of(%gift<to>) - $start) * $share - %gift<bit>.chars / 2;
        my $row    = RIM - 1 - 6 * 4 * $share * (1 - $share);
        write-at(@rows, $row.round.Int, $column.round.Int, %gift<bit>, $share < 0.5 ?? enamel-of(%gift<from>) !! enamel-of(%gift<to>));
    }
}

sub pan-left(Int $pan --> Int)  { $pan * PAN-WIDTH }
sub middle-of(Int $pan --> Int) { pan-left($pan) + PAN-WIDTH div 2 }
sub enamel-of(Int $pan --> Int) { %ENAMEL{PANS[$pan]} }

sub write-at(@rows, Int $row, Int $column, Str $text, Int $colour) {
    for $text.comb.kv -> $i, $letter {
        next unless is-in-the-scene($row, $column + $i);
        @rows[$row][$column + $i] = [$letter, $colour];
    }
}

sub is-in-the-scene(Int $row, Int $column --> Bool) {
    0 <= $row < SCENE-HEIGHT and 0 <= $column < SCENE-WIDTH;
}

#| A frame as lines, with colour only where it is wanted.
sub frame-lines(Int $number --> List) is export {
    frame($number).map(-> @row { @row.map({ .[1] ?? paint(.[0], .[1]) !! .[0] }).join.trim-trailing }).List;
}
