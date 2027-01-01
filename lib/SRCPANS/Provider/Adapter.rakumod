# Copyright Nige Ltd. Author: Nigel Hamilton.
# The fixed list of adapters.  A catalogue names one of these; it can never
# supply a command, a path or code of its own.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Provider::Native;
use SRCPANS::Provider::Local;
use SRCPANS::Provider::Worker;
use SRCPANS::Provider::Runtime;
use SRCPANS::Provider::Shipped;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Provider::Adapter;

my constant %ADAPTERS = %(
    'raku-batch'          => { version => 1, language => 'raku'   },
    'raku-rotor'          => { version => 1, language => 'raku', test-only => True },
    'raku-text-csv'       => { version => 1, language => 'raku'   },
    'raku-cro-template'   => { version => 1, language => 'raku'   },
    'raku-local'          => { version => 1, language => 'raku'   },
    'python-local'        => { version => 1, language => 'python', in-worker => True },
    'effect-queue'        => { version => 1, language => 'raku'   },
    'python-more-itertools-chunked' => { version => 1, language => 'python', operation => 'more_itertools.chunked' },
    'python-csv-reader'   => { version => 1, language => 'python', operation => 'csv.reader' },
    'perl-text-csv-xs'    => { version => 1, language => 'perl',   operation => 'Text::CSV_XS' },
);

sub adapter-named(Str $name --> Hash) is export {
    %ADAPTERS{$name} // shipped-adapter($name) // stop-with('UNSUPPORTED_CONTRACT', phrase('provider.this-srcpans-has-no-adapter', :$name));
}

#| A catalogue can be newer than this srcpans, and name what it lacks.
sub has-adapter(Str $name --> Bool) is export { so %ADAPTERS{$name} // shipped-adapter($name) }

#| An operation that travels with srcpans is its own adapter.
sub shipped-adapter(Str $name) {
    my $shipped = shipped-operation($name);
    $shipped ?? %( version => 1, language => $shipped<language>, :$shipped ) !! Nil;
}

#| What exactly does the joining: the adapter, its version, and for a
#| bridge the worker's own bytes.
sub adapter-identity(Str $name --> Str) is export {
    my %adapter = adapter-named($name);
    return "$name\@1+{shipped-digest(%adapter<shipped>)}" if %adapter<shipped>;
    my $worker  = %adapter<operation> || %adapter<in-worker> ?? '+' ~ worker-digest(%adapter<language>).substr(0, 16) !! '';
    $name ~ "\@" ~ %adapter<version> ~ $worker;
}

sub is-for-tests-only(Str $name --> Bool) is export { so adapter-named($name)<test-only> }

#| The one routine a selected provider answers with.
#|   project   where local code lives
#|   artefact  the unpacked upstream release a bridge runs
#|   effects   what an operation may do to the world, handed in by the caller
sub routine-for(%provider, IO::Path :$project, IO::Path :$artefact, :%effects --> Callable) is export {
    my $name    = %provider<adapter>;
    my $shipped = adapter-named($name)<shipped>;
    return shipped-routine($shipped) if $shipped;

    given $name {
        when 'raku-batch'        { &batch-natively }
        when 'raku-rotor'        { &rotor-by-default }
        when 'raku-text-csv'     { &read-csv }
        when 'raku-cro-template' { &render-cro-template }
        when 'raku-local'        { local-routine(%provider, $project) }
        when 'python-local'      { local-python-routine(%provider, $project) }
        when 'effect-queue'      { queueing-with(%effects<queue>) }
        default                  { bridged-routine(adapter-named($name), $artefact) }
    }
}

#| Raku runs here; anything else runs in a worker of its own.
sub shipped-routine(%shipped --> Callable) {
    return routine-in-raku(%shipped) if %shipped<language> eq 'raku';
    -> |inputs { ask-worker(%shipped<language>, %shipped<name>, inputs.list, sources => sources-of(%shipped)) }
}

sub local-python-routine(%provider, IO::Path $project --> Callable) {
    my %sources = local-python(%provider, $project);
    -> |inputs { ask-worker('python', %provider<routine>, inputs.list, :%sources) }
}

sub bridged-routine(%adapter, $artefact --> Callable) {
    -> |inputs { ask-worker(%adapter<language>, %adapter<operation>, inputs.list, |(code => $_ with $artefact)) }
}

#| Many calls at once, for trying a provider.  Local code nobody has
#| approved yet runs in the sandbox, never in this process.
sub answers-from(%provider, @many, IO::Path :$project, IO::Path :$artefact --> List) is export {
    my %adapter = adapter-named(%provider<adapter>);
    if %adapter<shipped> -> $shipped {
        return ask-worker-many($shipped<language>, $shipped<name>, @many, sources => sources-of($shipped));
    }
    return ask-worker-many(%adapter<language>, %adapter<operation>, @many, |(code => $_ with $artefact)) if %adapter<operation>;
    return ask-worker-many('python', %provider<routine>, @many, sources => local-python(%provider, $project)) if %provider<adapter> eq 'python-local';
    if %provider<adapter> eq 'raku-local' {
        return ask-worker-many('raku', "%provider<module>#%provider<routine>", @many, code => $project.add('lib'));
    }
    return answers-from-rakudo(%provider<adapter>, @many) if is-tried-in-rakudo(%provider<adapter>);

    my &routine = routine-for(%provider);
    @many.map({ one-answer(&routine, $_) }).eager.List;
}

sub one-answer(&routine, @inputs --> Hash) {
    CATCH {
        when X::SRCPANS { return %( error => .code, message => .message ) }
        default         { return %( error => 'ADAPTER_FAILED', message => .message ) }
    }
    %( result => routine(|@inputs) );
}

#| The queue is handed in, so a trial can hand in one that records and does
#| nothing.  Without one, nothing is queued.
sub queueing-with($queue --> Callable) {
    stop-with('LIVE_EFFECT', phrase('provider.this-operation-queues-work')) without $queue;
    -> Str $task, %payload, Str $key { $queue.add($task, %payload, $key) }
}
