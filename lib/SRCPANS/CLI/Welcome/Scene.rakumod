# Copyright Nige Ltd. Author: Nigel Hamilton.
# The opening scene: a curtain of dots falls into saucepans of
# different sizes, one for each language, and fills them.  Then the
# pans share what they made, and their lids go on.  Each frame is worked out
# from its number alone, so a test can look at any moment of it.  The scene
# fills the window it is given: the pans spread across it, and the curtain
# falls the whole way down.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::CLI::Dress;

unit class SRCPANS::CLI::Welcome::Scene;

constant SCENE-WIDTH  is export = 76;            # the smallest it can be
constant SCENE-HEIGHT is export = 11;
constant FALLING      is export = 34;            # frames of curtain
constant SHARING      is export = 40;            # frames of passing round
constant CLOSING      is export = 14;            # frames of lids going on
constant LAST-FRAME   is export = FALLING + SHARING + CLOSING;

#| Each language's pan in the smallest scene: how wide it is inside, and how
#| tall it stands.  A larger scene stretches them all alike, up to a point:
#| a pan with more than five rows of dots in it looks like a bucket.
my constant SIZES = %(
    raku       => %( inside => 10, tall => 6 ),
    perl       => %( inside => 6,  tall => 4 ),
    python     => %( inside => 8,  tall => 5 ),
    javascript => %( inside => 10, tall => 5 ),
    ruby       => %( inside => 6,  tall => 4 ),
    rust       => %( inside => 8,  tall => 5 ),
    go         => %( inside => 6,  tall => 4 ),
);
my constant GUESTS     = <rust go>;              # they join, in turn, when a window has room
my constant AROUND     = 7;                      # columns beside a pan at its smallest: handles, sides, a gap
my constant MOST-DOTS  = 5;                      # rows of them
my constant NOT-DOTS   = 3;                      # a pan's other rows: its rim, its name and its base
my constant TALLEST    = (MOST-DOTS + NOT-DOTS) / SIZES.values.map(*<tall>).max;

my constant DOT     = '•';                       # what falls, and what the pans hold
my constant KNOB    = 35;                        # IZ4's green, as on the lid of the logo
my constant DROP    = 7;                         # frames one lid takes to come down
my constant TRAIL   = 5;                         # rows behind the head of a strand
my constant FLIGHT  = 10;                        # frames an ingredient is in the air
my constant LONGEST = 5;                         # a handle grows no longer than this

#| What is passed round, from one pan to another.  Each leaves in turn, in an
#| order that keeps any two from meeting in the air.
my constant GIFTS = (
    { from => 0, to => 3, bit => '007'   },
    { from => 4, to => 1, bit => 'test'  },
    { from => 2, to => 0, bit => 'batch' },
    { from => 2, to => 6, bit => 'json'  },
    { from => 1, to => 0, bit => 'csv'   },
    { from => 1, to => 2, bit => 'queue' },
    { from => 0, to => 4, bit => 'page'  },
    { from => 5, to => 0, bit => 'crate' },
);

has Int $.width  = SCENE-WIDTH;
has Int $.height = SCENE-HEIGHT;                 # the pans stand on the last row
has Str $.title  = '';                           # everything falls behind it
has $!taller;                                    # than the smallest scene, as a ratio
has Int $!wall;                                  # how far in from its handle a pan's side is
has Int $!trail;
has @!pans;                                      # the languages there is room for
has @!gifts;                                     # what those pass round
has @!inside;                                    # one of each for every pan
has @!rim;
has @!left;
has @!enamel;

submethod TWEAK() {
    @!pans   = pans-that-fit($!width);
    @!gifts  = GIFTS.grep({ max(.<from to>) < @!pans });
    $!taller = $!height / SCENE-HEIGHT;
    $!trail  = (TRAIL * $!taller).round.Int;
    $!wall   = 1 + min(LONGEST, max(1, ($!width / SCENE-WIDTH).round.Int));
    my $around = 2 * $!wall + 3;                 # two handles, two sides and a gap
    my $wider  = ($!width - 1 - $around * @!pans) / @!pans.map({ SIZES{$_}<inside> }).sum;
    @!inside = @!pans.map({ max(SIZES{$_}<inside>, (SIZES{$_}<inside> * $wider).Int) });
    my $deeper = min($!taller, TALLEST);
    @!rim    = @!pans.map({ $!height - (SIZES{$_}<tall> * $deeper).round.Int });
    @!enamel = @!pans.map({ %ENAMEL{$_} });
    @!left   = (^@!pans).map(-> $pan { (@!inside.head($pan).sum + $around * $pan).Int });
}

#| The five that every window shows, and each guest there is width for.
sub pans-that-fit(Int $width --> List) {
    my @pans = PANS.list;
    for GUESTS.list -> $guest {
        last if smallest-width(|@pans, $guest) > $width;
        @pans.push($guest);
    }
    @pans.List;
}

sub smallest-width(*@pans --> Int) { (1 + @pans.map({ SIZES{$_}<inside> + AROUND }).sum).Int }

#| One frame: rows of cells, each a character and a colour (0 is none).
method frame(Int $number --> List) {
    my @rows = (^$!height).map({ [[' ', 0] xx $!width] });
    self!draw-curtain(@rows, $number) if $number < FALLING + TRAIL;
    self!draw-pan(@rows, $_, min(1, $number / FALLING)) for ^@!pans;
    self!draw-gifts(@rows, $number - FALLING) if $number >= FALLING;
    self!draw-lids(@rows, $number - FALLING - SHARING);
    self!write-at(@rows, self.title-row, self.title-column - 2, "  $!title  ", 0) if $!title;
    @rows.List;
}

#| The title is in the middle: across the window, and down the open space
#| that the tallest pan leaves when its lid is on.
method title-row(--> Int)    { (@!rim.min - 1) div 2 }
method title-column(--> Int) { ($!width - $!title.chars) div 2 }

#| A frame as lines, with colour only where it is wanted.
method lines(Int $number --> List) { self.frame($number).map({ in-colour($_) }).List }

#| Neighbours of one colour are painted together, so that a large window
#| does not get a colour for every cell.
sub in-colour(@row --> Str) {
    my ($line, $run, $colour) = '', '', 0;
    for @row -> $cell {
        if $cell[1] != $colour {
            $line ~= $colour ?? paint($run, $colour) !! $run;
            ($run, $colour) = '', $cell[1];
        }
        $run ~= $cell[0];
    }
    $line ~ ($colour ?? paint($run, $colour) !! $run.trim-trailing);
}

#| Columns above each pan, each falling at its own time and in its colour.
method !draw-curtain(@rows, Int $number) {
    for ^@!pans -> $pan { self!draw-shower(@rows, $pan, $number) }
}

method !draw-shower(@rows, Int $pan, Int $number) {
    for 0, 2 ...^ * >= @!inside[$pan] -> $across {
        my $head = (($number - ($across * 7 + $pan * 5) % 17) * $!taller).Int;
        self!draw-strand(@rows, $pan, $across, $head);
        self!draw-strand(@rows, $pan, $across, $head - @!rim[$pan] - $!trail);
    }
}

#| The head is bright and its trail fades, until the pan takes it.
method !draw-strand(@rows, Int $pan, Int $across, Int $head) {
    my $column = @!left[$pan] + $!wall + 1 + $across;
    for ^$!trail -> $behind {
        my $row = $head - $behind;
        next unless 0 <= $row < @!rim[$pan];
        @rows[$row][$column] = [DOT, $behind == 0 ?? 231 !! $behind < $!trail / 2 ?? @!enamel[$pan] !! 240];
    }
}

#| An open pan with < and > for handles, and as much in it as has fallen so far.
method !draw-pan(@rows, Int $pan, $full) {
    my ($left, $rim, $inside, $enamel) = @!left[$pan], @!rim[$pan], @!inside[$pan], @!enamel[$pan];
    my $name = %LANGUAGE-NAMES{@!pans[$pan]};
    my $room = ($inside - $name.chars) div 2;
    my $grip = '═' x ($!wall - 1);

    self!draw-contents(@rows, $pan, $full);
    self!write-at(@rows, $rim,     $left + $!wall, '┐' ~ ' ' x $inside ~ '┌', $enamel);
    self!write-at(@rows, $rim + 1, $left,          '<' ~ $grip ~ '╡' ~ ' ' x $room ~ $name ~ ' ' x ($inside - $room - $name.chars) ~ '╞' ~ $grip ~ '>', $enamel);
    self!write-at(@rows, $!height - 1, $left + $!wall, '╰' ~ '─' x $inside ~ '╯', $enamel);
}

#| The rows below the name fill with dots, from the bottom up.
method !draw-contents(@rows, Int $pan, $full) {
    my $inside = @!inside[$pan];
    my @below  = (@!rim[$pan] + 2 ..^ $!height - 1).reverse;
    my $level  = (@below * $inside * $full).Int;
    for @below.kv -> $up, $row {
        my $here = max(0, min($inside, $level - $up * $inside));
        self!write-at(@rows, $row, @!left[$pan] + $!wall, '│' ~ DOT x $here ~ ' ' x ($inside - $here) ~ '│', @!enamel[$pan]);
    }
}

#| The lids come down one after another, each until it meets its pan.
method !draw-lids(@rows, Int $since) {
    for ^@!pans -> $pan {
        my $time = $since - $pan;
        next unless $time > 0;
        self!draw-lid(@rows, $pan, (@!rim[$pan] * min(1, $time / DROP)).Int);
    }
}

method !draw-lid(@rows, Int $pan, Int $row) {
    my $left  = @!left[$pan] + $!wall;
    my $half  = (@!inside[$pan] - 1) div 2;
    my $right = @!inside[$pan] - $half - 1;
    self!write-at(@rows, $row,     $left, '╭' ~ '─' x $half ~ '┴' ~ '─' x $right ~ '╮', @!enamel[$pan]);
    self!write-at(@rows, $row - 1, $left + $half + 1, '◆', KNOB);
}

#| Each gift rises from one pan and lands in another, along an arc.
method !draw-gifts(@rows, Int $since) {
    my $between = (SHARING - FLIGHT) div (@!gifts - 1);
    for @!gifts.kv -> $turn, %gift {
        my $time = $since - $turn * $between;
        next unless 0 <= $time <= FLIGHT;
        self!draw-gift(@rows, %gift, $time / FLIGHT);
    }
}

method !draw-gift(@rows, %gift, $share) {
    my ($from, $to) = %gift<from to>;
    my $column = self!middle-of($from) + (self!middle-of($to) - self!middle-of($from)) * $share - %gift<bit>.chars / 2;
    my $climb  = 4 * $!taller * 4 * $share * (1 - $share);
    my $row    = @!rim[$from] - 1 + (@!rim[$to] - @!rim[$from]) * $share - $climb;
    self!write-at(@rows, max(0, $row.round.Int), $column.round.Int, %gift<bit>, $share < 0.5 ?? @!enamel[$from] !! @!enamel[$to]);
}

method !middle-of(Int $pan --> Int) { (@!left[$pan] + $!wall + 1 + @!inside[$pan] div 2).Int }

method !write-at(@rows, Int $row, Int $column, Str $text, Int $colour) {
    return unless 0 <= $row < $!height;
    for $text.comb.kv -> $i, $letter {
        @rows[$row][$column + $i] = [$letter, $colour] if 0 <= $column + $i < $!width;
    }
}
