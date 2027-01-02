# Copyright Nige Ltd. Author: Nigel Hamilton.
# Is a port finished?  Its words are filled in, its credit is whole, and its
# code gives the right answers.  The original is asked the same questions when
# it can be, in the sandbox, and a difference is shown, not hidden.
use v6.d;
use SRCPANS::Contract;
use SRCPANS::Document;
use SRCPANS::Evidence::Trial;
use SRCPANS::Failure;
use SRCPANS::Kit::Source;
use SRCPANS::Port::Draft;
use SRCPANS::Provider::Worker;
use SRCPANS::Rights;
use SRCPANS::Settings;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Port::Check;

my constant SAID-IN-FULL = <title problem when always protects catches>;
my constant IN-PYTHON    = q:to/PYTHON/;


    def _plain(value):
        if isinstance(value, dict):
            return {key: _plain(one) for key, one in value.items()}
        if isinstance(value, (str, int, float, bool, type(None))):
            return value
        return [_plain(one) for one in value]


    def run(*given):
        return _plain(THE_ORIGINAL(*given))
    PYTHON

#| A port as it stands on disk: { folder, origin, recipe, code, original }.
sub port-in(IO::Path $folder --> Hash) is export {
    stop-with('INVALID_ARGUMENT', phrase('port.not-one', folder => ~$folder)) unless PORT-FILES.values.map({ $folder.add($_).f }).all;
    my %origin = read-json-file($folder.add(PORT-FILES<origin>));
    my $file   = %origin<file> // '';
    my $to     = %origin<to> // 'raku';
    stop-with('INVALID_ARGUMENT', phrase('port.not-one', folder => ~$folder)) unless has-a-kit-in($to) and $folder.add(code-file($to)).f;
    stop-with('INVALID_DOCUMENT', phrase('port.not-one', folder => ~$folder)) unless $file ~~ / ^ 'original.' \w+ $ / and $folder.add($file).f;
    %( :$folder, :$to, :%origin, recipe => read-json-file($folder.add(PORT-FILES<recipe>)), code => $folder.add(code-file($to)).slurp, original => $folder.add($file).slurp );
}

#| What is still to be said, in the order it is asked for.
sub left-to-say(%port --> List) is export {
    my %recipe = %port<recipe>;
    (
        |SAID-IN-FULL.grep({ not (%recipe{$_} // '').trim }),
        |('inputs'  if not %recipe<inputs> or %recipe<inputs>.first({ not .<name> })),
        |('example' if (%recipe<example> // {})<words input output>.grep({ not $_ })),
        |("cases (at least {FEWEST-CASES})" if (%recipe<cases> // []) < FEWEST-CASES),
        |('made (who wrote it, people and machines, and how)' unless says-who-made-it(%recipe<made> // {})),
        |(code-file(%port<to>) if %port<code>.contains('NOT_WRITTEN:')),
    ).List;
}

#| Somebody or something wrote it, and the reader is told which.
sub says-who-made-it(%made --> Bool) {
    return False unless (%made<method> // '').trim;
    so %made<people> || %made<machines>;
}

#| The author's notice goes wherever their work does, and the licence is
#| still one that lets it.
sub check-credit(%port) is export {
    my %origin = %port<origin>;
    stop-with('RIGHTS_UNCLEARED', phrase('port.original-changed')) if digest-of-text(%port<original>) ne %origin<digest>;
    stop-with('RIGHTS_UNCLEARED', phrase('checks.is-under-which', name => %origin<repository>, licence => %origin<licence>)) unless permissive-choice(%origin<licence>).defined;
    stop-with('RIGHTS_UNCLEARED', phrase('port.credit-is-gone', file => code-file(%port<to>))) unless %port<code>.contains(credit-for(%origin, to => %port<to>).trim);
}

sub contract-of(%recipe --> Hash) is export {
    %(
        id => %recipe<slug>, version => 1, inputs => %recipe<inputs>,
        output => %( name => 'answer', type => %recipe<output> ), guarantees => [], effects => [],
    );
}

#| Every check there is, each with what came of it.
sub checks-on(%port --> List) is export {
    my %recipe = %port<recipe>;
    my $trial  = SRCPANS::Evidence::Trial.new(
        contract  => SRCPANS::Contract.from-record(contract-of(%recipe)),
        cases     => %recipe<cases invalid>:p.hash,
        provider  => %( id => 'port' ),
        answering => -> @many { ask-worker-many(%port<to>, 'port', @many, sources => %( port => %port<code> )) },
    );
    (|$trial.checks.grep(*<name> ne 'comparison' | 'guarantees'), beside-the-original(%port));
}

#| The same questions put to the original.  Only Python can be asked today,
#| and never outside the sandbox: nobody here has read that code yet.
sub beside-the-original(%port --> Hash) {
    my $language = %port<origin><language>;
    return omitted('comparison', phrase('port.cannot-ask', :$language), :!required) if $language ne 'python';
    return omitted('comparison', phrase('port.no-sandbox'), :!required) without sandbox-program();

    my @cases   = %port<recipe><cases>.list;
    my $text    = %port<original> ~ IN-PYTHON.subst('THE_ORIGINAL', %port<origin><parts>[*-1]<symbol>);
    my @answers = try ask-worker-many('python', 'port', @cases.map(*<inputs>).Array, sources => %( port => $text ));
    return omitted('comparison', phrase('port.would-not-run', why => $!.message), :!required) if $!;
    return omitted('comparison', phrase('port.would-not-run', why => @answers[0]<message>), :!required) if @answers.map(*<error>).all;

    my @apart = (@cases Z @answers).grep(-> ($case, $answer) { canonical($answer<result>) ne canonical($case<expected>) });
    %(
        name => 'comparison', required => False, with => phrase('port.the-original'), passed => @cases - @apart, failed => +@apart,
        outcome => @apart ?? 'differs' !! 'pass',
        first_difference => @apart ?? %( case => @apart[0][0]<id>, inputs => @apart[0][0]<inputs>, ours => @apart[0][0]<expected>, theirs => @apart[0][1]<result> // @apart[0][1]<message> ) !! Nil,
    );
}
