# Copyright Nige Ltd. Author: Nigel Hamilton.
# What a person meets when they type srcpans and nothing else.  The scene
# plays once, on a terminal with room for it; any key goes straight to the
# words.  SRCPANS_MOTION=0 keeps it still.
use v6.d;
use SRCPANS::Words;
use SRCPANS::CLI::Dress;
use SRCPANS::CLI::Welcome::Scene;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::CLI::Welcome;

my constant FRAME-SECONDS = 0.055;
my constant ROOM-AROUND   = 13;           # rows for the title, the words and the prompt: an ordinary window has 24

sub welcome() is export {
    my $has-room = is-on-a-terminal() && speaks-utf8() && terminal-size()[0] >= SCENE-WIDTH && terminal-size()[1] >= SCENE-HEIGHT + ROOM-AROUND;
    show-screen(welcome-screen(pans => not $has-room)) unless $has-room;
    return unless $has-room;

    clear-the-screen();
    print bold(paint(BRAND, 211) ~ " srcpans: {STRAPLINE}"), "\n";
    may-move() ?? play-scene() !! draw(LAST-FRAME);
    print words-below().join("\n"), "\n\n";
}

#| An empty screen to play on.  What was there scrolls up and is not lost.
sub clear-the-screen() { print "\n" x terminal-size()[1], "\e[H\e[J" }

#| The whole screen in plain words, for a pipe or a small window.
sub welcome-screen(Bool :$pans = True --> List) is export {
    ("{BRAND} srcpans: {STRAPLINE}", |('', |logo-lines(), '', '  Raku  Perl  Python  JavaScript  Ruby' if $pans), |words-below()).List;
}

sub words-below(--> List) {
    (
        '', |folded(INTRODUCTION), '',
        |table((
            ['srcpans find "keep the last short batch"', phrase('screens.has-somebody-cooked-this-already')],
            ['srcpans status',                           phrase('screens.what-this-project-uses')],
            ['srcpans prompt',                           CALL-TO-ACTION],
            ['srcpans help',                             'every command'],
        )),
        '', 'next:  srcpans find "what you want to do"',
    ).List;
}

sub may-move(--> Bool) { (%*ENV<SRCPANS_MOTION> // '1') ne '0' and $*OUT.t and $*IN.t }

#| Draw each frame over the last, until it ends or a key is pressed.
sub play-scene() {
    my $was = qx{stty -g </dev/tty 2>/dev/null}.trim;
    return draw(LAST-FRAME) unless $was;
    LEAVE { print "\e[?25h"; run <stty -F /dev/tty>, $was if $was }
    my $interrupted = signal(SIGINT).tap({ print "\e[?25h\n"; run <stty -F /dev/tty>, $was; exit 130 });
    LEAVE { .close with $interrupted }
    run <stty -F /dev/tty -icanon -echo min 0 time 0>;
    print "\e[?25l";

    for 0 .. LAST-FRAME -> $number {
        draw($number);
        last if $number == LAST-FRAME;
        sleep FRAME-SECONDS;
        print "\e[{SCENE-HEIGHT}A";
        next unless a-key-was-pressed();
        draw(LAST-FRAME);
        last;
    }
}

sub draw(Int $number) { print frame-lines($number).map({ "\r\e[2K$_\n" }).join }

sub a-key-was-pressed(--> Bool) {
    my $keys = open('/dev/tty', :r, :bin);
    LEAVE { .close with $keys }
    so $keys.read(16).elems;
}

sub terminal-size(--> List) {
    my @size = qx{stty size </dev/tty 2>/dev/null}.words.map(*.Int);
    @size == 2 ?? (@size[1], @size[0]) !! (80, 24);
}
