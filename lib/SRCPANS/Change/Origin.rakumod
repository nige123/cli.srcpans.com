# Copyright Nige Ltd. Author: Nigel Hamilton.
# One function in somebody's public repository, named so exactly that anybody
# can find the same bytes again: OWNER/REPO@COMMIT:PATH#FUNCTION.  Only that
# function is brought here, and only when the repository's own licence at that
# commit is the one srcpans has recorded.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Provider::Worker;
use SRCPANS::Rights;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Change::Origin;

constant LICENCE-FILES is export = <LICENSE LICENSE.md LICENSE.txt LICENCE LICENCE.md COPYING>;
my constant OPENS-A-FUNCTION = set <def sub method function func fn multi>;

#| The parts of what somebody typed.  A branch or a tag can move, so only a
#| whole commit will do, and a whole file is more than anybody needs.
sub origin-named(Str $said --> Hash) is export {
    my $parts = $said.subst(/ ^ 'https://' /, '').subst(/ ^ 'github.com/' /, '')
        ~~ / ^ (<[\w.-]>+ '/' <[\w.-]>+) '@' (<[0..9 a..f]> ** 40) ':' (<[\w./-]>+) '#' (<[\w-]>+) $ /;
    stop-with('INVALID_ARGUMENT', phrase('origin.name-it-so')) unless $parts;
    my %origin = repository => "https://github.com/$parts[0]", commit => ~$parts[1], path => ~$parts[2], symbol => ~$parts[3];
    stop-with('INVALID_ARGUMENT', phrase('origin.name-it-so')) if %origin<path>.split('/').first(* eq any('', '.', '..')).defined;
    %origin;
}

#| Fetch the one function a binding's own permissions allow, with where its
#| lines are and what they hash to.
sub read-origin(Str $said, %binding, %policy, Bool :$offline --> Hash) is export {
    my %origin   = origin-named($said);
    my %upstream = |%binding<provider>, rights => %binding<rights>;
    check-permission($_, %upstream, %policy) for <inspect adapt>;
    stop-with('SOURCE_UNAVAILABLE', phrase('origin.offline')) if $offline;
    check-licence-there(%origin, %upstream);

    my $whole = text-at(%origin, %origin<path>) // stop-with('SOURCE_UNAVAILABLE', phrase('origin.no-such-file', path => %origin<path>));
    my @found = the-function($whole.lines, %origin<symbol>);
    my $text  = $whole.lines[@found[0] .. @found[1]].join("\n") ~ "\n";
    %( |%origin, lines => [@found[0] + 1, @found[1] + 1], digest => digest-of-text($text), :$text, licence => %binding<rights><licence>,
       may_go_to_a_model => may('send-to-model', %binding<rights>, %policy) );
}

#| The recorded permission was read from one licence.  Another repository, or
#| the same one under other terms, is not covered by it.
sub check-licence-there(%origin, %upstream) {
    my $there  = LICENCE-FILES.map({ text-at(%origin, $_) }).first(*.defined);
    my $agreed = one-spacing(%upstream<rights><notice> // '');
    return if $there.defined and $agreed and one-spacing($there).contains($agreed);
    stop-with('RIGHTS_UNCLEARED', phrase('origin.another-licence', title => %upstream<title>, repository => %origin<repository>), action => 'adapt');
}

sub one-spacing(Str $text --> Str) { $text.words.join(' ') }

#| A file at that commit, or nothing.  SRCPANS_SOURCE_FROM names a mirror on
#| this machine, laid out as OWNER/REPO/COMMIT/PATH.
sub text-at(%origin, Str $path) is export {
    my $place = "{%origin<repository>.split('github.com/')[1]}/%origin<commit>/$path";
    with (%*ENV<SRCPANS_SOURCE_FROM> // '').trim || Nil -> $mirror {
        my $file = $mirror.IO.add($place);
        return $file.f ?? $file.slurp !! Nil;
    }
    fetched($place);
}

sub fetched(Str $place) {
    my $file = private-folder('incoming').add("source-$*PID-{(^1_000_000_000).pick}");
    LEAVE { $file.unlink if $file and $file.e }
    my %ended = run-bounded(['curl', '--disable', '-sSf', '--proto', '=https', '--max-filesize', ~MOST-SOURCE-FILE-BYTES, '-o', ~$file, '--', SOURCE-URL ~ $place], '', seconds => 60);
    return Nil if %ended<exit> or not $file.f;
    try $file.slurp;
}

#| The first and last line of a function: from the line that opens it to the
#| next one no deeper than it.  Two of one name is a question, not a guess.
sub the-function(@lines, Str $symbol --> List) is export {
    my @opens = (^@lines).grep({ opens(@lines[$_], $symbol) });
    stop-with('SOURCE_UNAVAILABLE', phrase('origin.not-one-function', :$symbol, count => +@opens)) unless @opens == 1;

    my $first = @opens[0];
    my $depth = indent-of(@lines[$first]);
    my $next  = ($first ^..^ +@lines).first({ ends-it(@lines[$_], $depth) }) // +@lines;
    my $last  = $next < @lines && @lines[$next].trim.starts-with('}') ?? $next !! $next - 1;
    $last-- while $last > $first and not @lines[$last].trim;
    stop-with('INVALID_ARGUMENT', phrase('origin.too-long', :$symbol, most => MOST-SOURCE-LINES)) if $last - $first >= MOST-SOURCE-LINES;
    ($first, $last);
}

sub opens(Str $line, Str $symbol --> Bool) {
    return False unless $line ~~ / ^ \h* ((<[a..z]>+ \h+)+) (<[\w-]>+) /;
    return False unless ~$1 eq $symbol;
    so (~$0).words.any ∈ OPENS-A-FUNCTION;
}

#| A line that closes the list of inputs belongs to the function.
sub ends-it(Str $line, Int $depth --> Bool) {
    return False unless $line.trim;
    return False if $line.trim.starts-with(')');
    return False if $line.trim eq '{';
    indent-of($line) <= $depth;
}

sub indent-of(Str $line --> Int) { $line.chars - $line.trim-leading.chars }

#| What the lock keeps of it: where, and which bytes, but not the bytes.
sub where-from(%origin --> Hash) is export { %( <repository commit path symbol lines digest>.map({ $_ => %origin{$_} }) ) }

#| The author's own words travel at the top of anything made from their work.
sub with-credit(Str $code, %origin, %rights --> Str) is export {
    return $code if one-spacing($code.subst(/ ^^ '#' /, '', :g)).contains(one-spacing(%rights<notice>));
    my @said = phrase('origin.made-from', symbol => %origin<symbol>, path => %origin<path>), "%origin<repository>/blob/%origin<commit>/%origin<path>", '', |%rights<notice>.trim.lines;
    @said.map({ "# $_".trim-trailing ~ "\n" }).join ~ "\n" ~ $code;
}
