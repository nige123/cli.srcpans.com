# Copyright Nige Ltd. Author: Nigel Hamilton.
# A port is a folder: where the original came from, the original itself, what
# the code must do, and the code.  A person or their agent fills in the last
# two, with STYLE.md beside them to say how ours is written.  The author's own notice is in it before the first line is written.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Failure;
use SRCPANS::Kit::Source;
use SRCPANS::Kit::Style;
use SRCPANS::Settings;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Port::Draft;

constant PORT-FILES is export = %( origin => 'source.json', recipe => 'recipe.json' );

#| How a file of each language we write in ends, and what its first lines are.
my constant %CODE = %( raku => 'raku', perl => 'pl', python => 'py', javascript => 'js' );

sub code-ending(Str $language --> Str) is export { %CODE{$language} }
sub code-file(Str $language --> Str) is export { "run.%CODE{$language}" }

#| The endings an original is kept under, so an editor colours it.
my constant %ENDINGS = %( python => 'py', perl => 'pl', javascript => 'js', typescript => 'ts', ruby => 'rb', go => 'go', rust => 'rs', php => 'php', lua => 'lua', julia => 'jl' );

sub lay-out-port(Str $name, %origin, IO::Path $folder, Str :$to = 'raku' --> Hash) is export {
    stop-with('INVALID_ARGUMENT', phrase('actions.is-already-there-choose', into => ~$folder)) if $folder.e;
    my %told  = %origin.grep(*.key ne 'text').hash;
    my $copy  = "original.{%ENDINGS{%origin<language>} // 'txt'}";
    my %files =
        PORT-FILES<origin> => pretty-json(%( |%told, file => $copy, :$to, style => without-its-place(style-here()) )) ~ "\n",
        PORT-FILES<recipe> => pretty-json(blank-recipe($name)) ~ "\n",
        code-file($to)     => credit-for(%origin, :$to) ~ "\n" ~ first-lines($to) ~ "\n",
        'STYLE.md'         => how-ours-is-written($to),
        $copy              => %origin<text>,
        'LICENSE'          => %origin<notice>;
    write-whole($folder.add(.key), .value) for %files;
    %files;
}

#| Code that says it is not written yet, in the language it will be in.
sub first-lines(Str $to --> Str) {
    given $to {
        when 'perl'       { phrase('port.first-lines-perl') }
        when 'python'     { phrase('port.first-lines-python') }
        when 'javascript' { phrase('port.first-lines-javascript') }
        default           { phrase('port.first-lines-raku') }
    }
}

#| Which folder a skill was in is this machine's business.
sub without-its-place(%style --> Hash) { %style.grep(*.key ne 'folder').hash }

#| What whoever writes the code is to read first.  The rules are the skill's,
#| and are read where they are; here is only what a language does its own way.
sub how-ours-is-written(Str $to --> Str) {
    my %style = style-here();
    my $where = %style<standing> eq 'resolved'
        ?? phrase('port.read-the-style', |(%style<skill folder digest>:p).hash)
        !! phrase('port.style-missing', skill => %style<skill>);
    my $ways  = %?RESOURCES<kit/idioms.md>.IO.slurp.split(/ ^^ '## ' /).first(*.starts-with(%LANGUAGE-NAMES{$to})) // '';
    "# {phrase('port.style-title')}\n\n$where\n\n## $ways";
}

#| Everything a person has to say.  Nothing in it is guessed from the code:
#| a port that copies the original's answers copies its mistakes.
sub blank-recipe(Str $name --> Hash) {
    %(
        schema => 'srcpans.port/1', slug => $name, title => '', problem => '', terms => [],
        when => '', always => '', protects => '', catches => '',
        inputs => [%( name => '', type => 'text', error => 'INVALID_TEXT' ),], output => 'text',
        example => %( words => '', input => '', output => '' ),
        cases => [], invalid => [], gaps => [],
        made => %( method => '', people => [], machines => [], copyright => %( standing => 'unresolved', holders => [], why => phrase('port.owner-unsaid') ) ),
    );
}

#| The lines that open the Raku: what it was made from, and whose that is.
sub credit-for(%origin, Str :$to = 'raku' --> Str) is export {
    my $mark    = comment-mark($to);
    my $symbols = %origin<parts>.map(*<symbol>).join(', ');
    my @said    = phrase('origin.made-from', symbol => $symbols, path => %origin<path>),
        "%origin<repository>/blob/%origin<commit>/%origin<path>", '', |%origin<notice>.trim.lines;
    @said.map({ "$mark $_".trim-trailing ~ "\n" }).join;
}
