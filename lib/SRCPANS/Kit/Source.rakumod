# Copyright Nige Ltd. Author: Nigel Hamilton.
# A recipe's code as a module of its own language, for somebody who will
# never install srcpans.  The lines are the ones that were checked: only the
# name of the routine changes, and how it finds the others it uses.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Provider::Shipped;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Kit::Source;

#| How each language names things, and how one file asks for another.
#|   starts   the line an operation begins with, and what it becomes
my constant %WAYS = %(
    raku => %(
        routine => -> $name { $name },
        file    => -> $of, $name { "lib/Recipe/{titled($of)}{$name eq $of ?? '' !! '/' ~ titled($name)}.rakumod" },
        opening => -> $of, $name { "use v6.d;\nunit module Recipe::{titled($of)}{$name eq $of ?? '' !! '::' ~ titled($name)};\n" },
        asks    => -> $of, $name { "use Recipe::{titled($of)}::{titled($name)};\n" },
        calls   => -> $routine { "(\&$routine)" },
        closing => '',
    ),
    perl => %(
        routine => -> $name { $name.subst('-', '_', :g) },
        file    => -> $of, $name { "lib/Recipe/{titled($of)}{$name eq $of ?? '' !! '/' ~ titled($name)}.pm" },
        opening => -> $of, $name { "package Recipe::{titled($of)}{$name eq $of ?? '' !! '::' ~ titled($name)};\nuse v5.36;\nuse utf8;\nuse Exporter 'import';\nour \@EXPORT_OK = ('{routine-called($name, 'perl')}');\n" },
        asks    => -> $of, $name { "use Recipe::{titled($of)}::{titled($name)} '{routine-called($name, 'perl')}';\n" },
        calls   => -> $routine { "\\\&$routine" },
        closing => "\n1;\n",
    ),
    python => %(
        routine => -> $name { $name.subst('-', '_', :g) },
        file    => -> $of, $name { "{$of.subst('-', '_', :g)}/{$name eq $of ?? '__init__' !! $name.subst('-', '_', :g)}.py" },
        opening => -> $of, $name { '' },
        asks    => -> $of, $name { "from .{$name.subst('-', '_', :g)} import {routine-called($name, 'python')}\n" },
        calls   => -> $routine { $routine },
        closing => '',
    ),
    javascript => %(
        routine => -> $name { $name.split('-').kv.map(-> $at, $word { $at ?? $word.tc !! $word }).join },
        file    => -> $of, $name { $name eq $of ?? 'index.js' !! "parts/$name.js" },
        opening => -> $of, $name { '' },
        asks    => -> $of, $name { "import \{ {routine-called($name, 'javascript')} \} from \"./{$name}.js\";\n" },
        calls   => -> $routine { $routine },
        closing => '',
    ),
);

sub titled(Str $name --> Str) is export { $name.split('-').map(*.tc).join }

sub has-a-kit-in(Str $language --> Bool) is export { %WAYS{$language}:exists }

#| What the routine is called in this language.  Code that already uses that
#| name, for the library routine it calls, gets another for its own.
sub routine-called(Str $name, Str $language --> Str) is export {
    my $plain = %WAYS{$language}<routine>($name);
    my $text  = sources-of(%( :$language, :$name )){$name};
    return $plain unless $text ~~ / <|w> $plain <|w> /;
    %WAYS{$language}<routine>("recipe-$name");
}

sub main-file(Str $name, Str $language --> Str) is export { %WAYS{$language}<file>($name, $name) }

#| Every file of code: path => text.
#|   above   the lines each file opens with, as plain text
sub code-files(%operation, Str :$above! --> Hash) is export {
    my ($language, $of) = %operation<language name>;
    my %texts = sources-of(%operation);
    %texts.map({ %WAYS{$language}<file>($of, .key) => one-file($language, $of, .key, .value, $above) }).hash;
}

sub one-file(Str $language, Str $of, Str $name, Str $text, Str $above --> Str) {
    my %way   = %WAYS{$language};
    my $mark  = comment-mark($language);
    my @lines = $text.lines;
    my @notes = @lines.toggle(*.starts-with($mark)).grep({ not .starts-with("$mark uses:") });
    my $body  = @lines.skip(@lines.toggle(*.starts-with($mark)).elems).join("\n").trim;

    my $asks  = used-by($text).map({ asks-from($language, $of, $name, $_) }).join;
    my $code  = called-by-name($body, $language, routine-called($name, $language));
    $code     = $code.subst(/ 'operation(' <["']> (<[\w-]>+) <["']> ')' /, { %way<calls>(routine-called(~$0, $language)) }, :g);
    my $top   = $above.lines.map({ "$mark $_".trim-trailing ~ "\n" }).join;
    my $start = %way<opening>($of, $name) ~ $asks;
    "$top$mark\n{@notes.join("\n")}\n{$start ?? "$start\n" !! ''}\n$code\n%way<closing>";
}

#| JavaScript's main file is one folder above the others it is made of.
sub asks-from(Str $language, Str $of, Str $name, Str $wanted --> Str) {
    my $asks = %WAYS{$language}<asks>($of, $wanted);
    return $asks unless $language eq 'javascript' and $name eq $of;
    $asks.subst('"./', '"./parts/');
}

#| The one line that changes: run() becomes the recipe's own name.
sub called-by-name(Str $body, Str $language, Str $routine --> Str) {
    my $code = do given $language {
        when 'raku'       { $body.subst(/ ^^ 'sub run(' (<-[)]>*) ')' \h* '{' /, { "sub $routine\($0) is export \{" }) }
        when 'perl'       { $body.subst(/ ^^ 'sub (' /, "sub $routine (").subst(/ ^^ '};' $$ /, '}') }
        when 'python'     { $body.subst(/ ^^ 'def run(' /, "def $routine\(") }
        when 'javascript' { $body.subst(/ ^^ 'function run(' /, "export function $routine\(") }
    };
    stop-with('UNSUPPORTED_CONTRACT', phrase('kit.no-routine', :$routine)) if $code eq $body;
    calls-itself-by-name($code, $routine);
}

#| One that calls itself has to use its new name too.
sub calls-itself-by-name(Str $code, Str $routine --> Str) {
    $code.subst(/ <!after <[\w.$&:-]>> 'run(' /, "$routine\(", :g);
}

sub comment-mark(Str $language --> Str) is export { $language eq 'javascript' ?? '//' !! '#' }
