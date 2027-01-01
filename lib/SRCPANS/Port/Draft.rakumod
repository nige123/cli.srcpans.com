# Copyright Nige Ltd. Author: Nigel Hamilton.
# A port is a folder: where the original came from, the original itself, what
# the Raku must do, and the Raku.  A person or their agent fills in the last
# two.  The author's own notice is in it before the first line is written.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Failure;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Port::Draft;

constant PORT-FILES is export = %( origin => 'source.json', recipe => 'recipe.json', code => 'run.raku' );

#| The endings an original is kept under, so an editor colours it.
my constant %ENDINGS = %( python => 'py', perl => 'pl', javascript => 'js', typescript => 'ts', ruby => 'rb', go => 'go', rust => 'rs', php => 'php', lua => 'lua', julia => 'jl' );

sub lay-out-port(Str $name, %origin, IO::Path $folder --> Hash) is export {
    stop-with('INVALID_ARGUMENT', phrase('actions.is-already-there-choose', into => ~$folder)) if $folder.e;
    my %told  = %origin.grep(*.key ne 'text').hash;
    my $copy  = "original.{%ENDINGS{%origin<language>} // 'txt'}";
    my %files =
        PORT-FILES<origin> => pretty-json(%( |%told, file => $copy )) ~ "\n",
        PORT-FILES<recipe> => pretty-json(blank-recipe($name)) ~ "\n",
        PORT-FILES<code>   => credit-for(%origin) ~ "\n" ~ phrase('port.first-lines') ~ "\n",
        $copy              => %origin<text>,
        'LICENSE'          => %origin<notice>;
    write-whole($folder.add(.key), .value) for %files;
    %files;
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
    );
}

#| The lines that open the Raku: what it was made from, and whose that is.
sub credit-for(%origin --> Str) is export {
    my $symbols = %origin<parts>.map(*<symbol>).join(', ');
    my @said    = phrase('origin.made-from', symbol => $symbols, path => %origin<path>),
        "%origin<repository>/blob/%origin<commit>/%origin<path>", '', |%origin<notice>.trim.lines;
    @said.map({ "# $_".trim-trailing ~ "\n" }).join;
}
