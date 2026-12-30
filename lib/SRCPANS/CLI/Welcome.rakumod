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
my constant ROOM-AROUND   = 12;           # rows for the words and the prompt: an ordinary window has 24
my constant TITLE         = "{BRAND} srcpans: {STRAPLINE}";

sub welcome() is export {
    my ($width, $height) = terminal-size();
    my $has-room = is-on-a-terminal() && speaks-utf8() && $width >= SCENE-WIDTH && $height >= SCENE-HEIGHT + ROOM-AROUND;
    return show-screen(welcome-screen()) unless $has-room;

    my $scene = SRCPANS::CLI::Welcome::Scene.new(:$width, height => $height - ROOM-AROUND, title => TITLE);
    clear-the-screen($height);
    print go-to($scene.height + 1), words-below().join("\n");
    may-move() ?? play($scene) !! draw($scene, LAST-FRAME);
    print go-to($height);
}

#| An empty screen to play on.  What was there scrolls up and is not lost.
sub clear-the-screen(Int $height) { print "\n" x $height, "\e[H\e[J" }

#| A place on the screen, counted from 1.
sub go-to(Int $row, Int $column = 1 --> Str) { "\e[$row;{$column}H" }

#| The whole screen in plain words, for a pipe or a small window.
sub welcome-screen(--> List) is export {
    (TITLE, |('', |logo-lines(), '', '  Raku  Perl  Python  JavaScript  Ruby'), |words-below()).List;
}

sub words-below(--> List) {
    (
        '', |folded(INTRODUCTION, width => SCENE-WIDTH), '',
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
sub play($scene) {
    my $was = qx{stty -g </dev/tty 2>/dev/null}.trim;
    return draw($scene, LAST-FRAME) unless $was;
    LEAVE { print "\e[?25h"; set-terminal($was) }
    my $interrupted = signal(SIGINT).tap({ print go-to($scene.height + ROOM-AROUND), "\e[?25h"; set-terminal($was); exit 130 });
    LEAVE { .close with $interrupted }
    set-terminal('-icanon -echo min 0 time 0');
    print "\e[?25l";
    draw-until-it-ends($scene);
}

#| The clock says which frame it is, so a large window drops a few and takes
#| no longer than a small one.
sub draw-until-it-ends($scene) {
    my $began = now;
    loop {
        my $number = min(LAST-FRAME, ((now - $began) / FRAME-SECONDS).Int);
        draw($scene, $number);
        return if $number == LAST-FRAME;
        return draw($scene, LAST-FRAME) if a-key-was-pressed();
        sleep max(0, $began + ($number + 1) * FRAME-SECONDS - now);
    }
}

sub draw($scene, Int $number) {
    print go-to(1), $scene.lines($number).map({ "$_\e[K" }).join("\r\n"),
        go-to($scene.title-row + 1, $scene.title-column + 1), bold(TITLE.subst(BRAND, paint(BRAND, 211)));
}

#| Told through its input, which Linux and macOS both understand.
sub set-terminal(Str $how) { shell "stty $how </dev/tty 2>/dev/null" }

sub a-key-was-pressed(--> Bool) {
    my $keys = open('/dev/tty', :r, :bin);
    LEAVE { .close with $keys }
    so $keys.read(16).elems;
}

sub terminal-size(--> List) {
    my @size = qx{stty size </dev/tty 2>/dev/null}.words.map(*.Int);
    @size == 2 ?? (@size[1], @size[0]) !! (80, 24);
}
