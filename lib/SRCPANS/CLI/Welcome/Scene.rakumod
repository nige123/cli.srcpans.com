# Copyright Nige Ltd. Author: Nigel Hamilton.
# The opening scene: a curtain of noughts and ones falls into saucepans of
# different sizes, one for each language, and fills them with dots.  Then the
# pans share what they made, and their lids go on.  Each frame is worked out
# from its number alone, so a test can look at any moment of it.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::CLI::Dress;

unit module SRCPANS::CLI::Welcome::Scene;

constant SCENE-WIDTH  is export = 76;
constant SCENE-HEIGHT is export = 11;            # the pans stand on the last row
constant FALLING      is export = 34;            # frames of curtain
constant SHARING      is export = 40;            # frames of passing round
constant CLOSING      is export = 12;            # frames of lids going on
constant LAST-FRAME   is export = FALLING + SHARING + CLOSING;

#| Each language's pan: how wide it is inside, and how tall it stands.
my constant SIZES = %(
    raku       => %( inside => 10, tall => 6 ),
    perl       => %( inside => 6,  tall => 4 ),
    python     => %( inside => 8,  tall => 5 ),
    javascript => %( inside => 10, tall => 5 ),
    ruby       => %( inside => 6,  tall => 4 ),
);

my constant AROUND = 7;                          # two sides, two handles and a gap
my constant WALL   = 2;                          # how far in from its handle a pan's side is
my constant KNOB   = 35;                         # IZ4's green, as on the lid of the logo
my constant DROP   = 7;                          # frames one lid takes to come down
my constant TRAIL  = 5;
my constant FLIGHT = 10;                         # frames an ingredient is in the air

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
    draw-pans(@rows, $number);
    draw-gifts(@rows, $number - FALLING) if $number >= FALLING;
    draw-lids(@rows, $number - FALLING - SHARING);
    @rows.List;
}

#| Columns above each pan, each falling at its own time and in its colour.
sub draw-curtain(@rows, Int $number) {
    draw-shower(@rows, $_, $number) for ^PANS;
}

sub draw-shower(@rows, Int $pan, Int $number) {
    for 0, 2 ...^ * >= inside-of($pan) -> $across {
        my $head = $number - ($across * 7 + $pan * 5) % 17;
        draw-strand(@rows, $pan, $across, $head);
        draw-strand(@rows, $pan, $across, $head - rim-of($pan) - TRAIL);
    }
}

#| The head is bright and its trail fades, until the pan takes it.
sub draw-strand(@rows, Int $pan, Int $across, Int $head) {
    my $column = pan-left($pan) + WALL + 1 + $across;
    for ^TRAIL -> $behind {
        my $row = $head - $behind;
        next unless 0 <= $row < rim-of($pan);
        @rows[$row][$column] = [digit-at($row, $column), $behind == 0 ?? 231 !! $behind < 3 ?? enamel-of($pan) !! 240];
    }
}

#| A nought or a one: no pattern to see, and the same one every time.
sub digit-at(Int $row, Int $column --> Str) { ~((($column * 7919 + $row * 104729) +^ (($column + 3) * ($row + 5) * 613)) div 16 % 2) }

sub draw-pans(@rows, Int $number) {
    draw-pan(@rows, $_, min(1, $number / FALLING)) for ^PANS;
}

#| An open pan with < and > for handles, and as much in it as has fallen so far.
sub draw-pan(@rows, Int $pan, $full) {
    my ($left, $rim, $inside, $enamel) = pan-left($pan), rim-of($pan), inside-of($pan), enamel-of($pan);
    my $name = %LANGUAGE-NAMES{PANS[$pan]};
    my $room = ($inside - $name.chars) div 2;

    draw-contents(@rows, $pan, $full);
    write-at(@rows, $rim,     $left + WALL, '┐' ~ ' ' x $inside ~ '┌', $enamel);
    write-at(@rows, $rim + 1, $left,        '<═╡' ~ ' ' x $room ~ $name ~ ' ' x ($inside - $room - $name.chars) ~ '╞═>', $enamel);
    write-at(@rows, SCENE-HEIGHT - 1, $left + WALL, '╰' ~ '─' x $inside ~ '╯', $enamel);
}

#| The rows below the name fill with dots, from the bottom up.
sub draw-contents(@rows, Int $pan, $full) {
    my @inside = (rim-of($pan) + 2 ..^ SCENE-HEIGHT - 1).reverse;
    my $level  = (@inside * inside-of($pan) * $full).Int;
    for @inside.kv -> $up, $row {
        my $here = max(0, min(inside-of($pan), $level - $up * inside-of($pan)));
        my $dots = '•' x $here ~ ' ' x (inside-of($pan) - $here);
        write-at(@rows, $row, pan-left($pan) + WALL, "│$dots│", enamel-of($pan));
    }
}

#| The lids come down one after another, each until it meets its pan.
sub draw-lids(@rows, Int $since) {
    for ^PANS -> $pan {
        my $time = $since - $pan;
        next unless $time > 0;
        draw-lid(@rows, $pan, (rim-of($pan) * min(1, $time / DROP)).Int);
    }
}

sub draw-lid(@rows, Int $pan, Int $row) {
    my $left  = pan-left($pan) + WALL;
    my $half  = (inside-of($pan) - 1) div 2;
    my $right = inside-of($pan) - $half - 1;
    write-at(@rows, $row,     $left, '╭' ~ '─' x $half ~ '┴' ~ '─' x $right ~ '╮', enamel-of($pan));
    write-at(@rows, $row - 1, $left + $half + 1, '◆', KNOB);
}

#| Each gift rises from one pan and lands in another, along an arc.
sub draw-gifts(@rows, Int $since) {
    for GIFTS.kv -> $turn, %gift {
        my $time = $since - $turn * 5;
        next unless 0 <= $time <= FLIGHT;
        my $share  = $time / FLIGHT;
        my $start  = middle-of(%gift<from>);
        my $column = $start + (middle-of(%gift<to>) - $start) * $share - %gift<bit>.chars / 2;
        my $leaves = rim-of(%gift<from>) - 1;
        my $lands  = rim-of(%gift<to>) - 1;
        my $row    = $leaves + ($lands - $leaves) * $share - 4 * 4 * $share * (1 - $share);
        write-at(@rows, $row.round.Int, $column.round.Int, %gift<bit>, $share < 0.5 ?? enamel-of(%gift<from>) !! enamel-of(%gift<to>));
    }
}

sub inside-of(Int $pan --> Int) { SIZES{PANS[$pan]}<inside> }
sub rim-of(Int $pan --> Int)    { SCENE-HEIGHT - SIZES{PANS[$pan]}<tall> }
sub pan-left(Int $pan --> Int)  { (^$pan).map({ inside-of($_) + AROUND }).sum.Int }
sub middle-of(Int $pan --> Int) { pan-left($pan) + (inside-of($pan) + AROUND) div 2 }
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
