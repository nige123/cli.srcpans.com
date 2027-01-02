# Copyright Nige Ltd. Author: Nigel Hamilton.
# How words are dressed for a person: colour, marks and a row of air on a
# terminal; the words alone anywhere else.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Words;

unit module SRCPANS::CLI::Dress;

constant BRAND is export = '◉━';

#| One mark a state, the same in every screen.
constant %MARKS is export = %(
    native => '●', bridged => '◐', 'needs-recheck' => '?', none => '○',
    done => '✓', failed => '✗', waiting => '◇',
);

my constant %PLAIN-MARKS = %( '◉━' => '(o)-', '●' => '*', '◐' => '~', '○' => '-', '✓' => 'ok', '✗' => 'x', '◇' => '!', '◆' => 'o' );

#| The enamel of each language's pan.
constant %ENAMEL is export = %( raku => 211, perl => 222, python => 117, javascript => 151, ruby => 183, rust => 173, go => 80 );

#| IZ4's green: the lid on the pans, and the diamond that is its knob.
constant LID-GREEN is export = 35;

my constant %MARK-COLOURS = %( '●' => 114, '✓' => 114, '✗' => 203, '◐' => 117, '?' => 221, '◇' => 221, '○' => 245, '◉━' => 211 );

sub is-on-a-terminal(--> Bool) is export {
    given %*ENV<SRCPANS_COLOR> // '' {
        when '1' { return True }
        when '0' { return False }
    }
    $*OUT.t and (%*ENV<TERM> // '') ne 'dumb';
}

sub wants-colour(--> Bool) is export { is-on-a-terminal() and not (%*ENV<NO_COLOR> // '') }

sub speaks-utf8(--> Bool) is export {
    so (%*ENV<LC_ALL> || %*ENV<LC_CTYPE> || %*ENV<LANG> || 'UTF-8').lc ~~ /'utf' '-'? '8'/;
}

sub paint(Str $text, Int $colour --> Str) is export {
    wants-colour() ?? "\e[38;5;{$colour}m$text\e[0m" !! $text;
}

sub bold(Str $text --> Str) is export { wants-colour() ?? "\e[1m$text\e[0m" !! $text }

#| Print a screen: its lines are plain words, and only here are they dressed.
sub show-screen(@lines) is export {
    my @dressed = @lines.map({ dressed($_) });
    @dressed = '', |@dressed, '' if is-on-a-terminal();
    $*OUT.print(@dressed.join("\n") ~ "\n");
}

sub dressed(Str $line is copy --> Str) {
    $line = bold($line) if $line.starts-with(BRAND) or $line.starts-with('next:');
    $line .= subst(/ '◉━' | <[●✓✗◐?◇○]> <?before \s | $> /, { paint(~$/, %MARK-COLOURS{~$/} // 250) }, :g) if wants-colour();
    speaks-utf8() ?? $line !! $line.trans(%PLAIN-MARKS.keys.sort(-*.chars).Array => %PLAIN-MARKS.keys.sort(-*.chars).map({ %PLAIN-MARKS{$_} }).Array);
}

#| The stacked pans, each in its language's enamel, under IZ4's green lid.
sub logo-lines(--> List) is export {
    (LOGO.list Z (LID-GREEN, |%ENAMEL<raku perl python>)).map(-> ($line, $colour) { paint($line, $colour) }).List;
}

#| Rows in columns, the last column free to run.
sub table(@rows, Str :$indent = '  ' --> List) is export {
    return () unless @rows;
    my @widths = (^@rows[0].elems).map(-> $i { @rows.map({ .[$i].chars }).max });
    @rows.map(-> @row { ($indent ~ @row.kv.map(-> $i, $cell { $i == @row.end ?? $cell !! $cell.fmt("%-{@widths[$i]}s") }).join('  ')).trim-trailing }).List;
}

#| Words folded to a width a person reads comfortably.
sub folded(Str $text, Int :$width = 72, Str :$indent = '' --> List) is export {
    my @lines = '';
    for $text.words -> $word {
        @lines.push('') if @lines.tail.chars + $word.chars + 1 > $width and @lines.tail;
        @lines.tail ~= (@lines.tail ?? ' ' !! '') ~ $word;
    }
    @lines.map($indent ~ *).List;
}
