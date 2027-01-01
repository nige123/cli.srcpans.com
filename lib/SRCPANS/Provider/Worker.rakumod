# Copyright Nige Ltd. Author: Nigel Hamilton.
# Runs one call of another language's code in a process of its own.  It has
# no network, no secrets, a time limit and an output limit.  The command is
# built from fixed parts here; nothing in a catalogue can add to it.
use v6.d;
use JSON::Fast;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Provider::Worker;

#| How each worker language is started, and the file that answers.
my constant %WORKERS = %(
    python => { program => 'python3', file => 'python-worker.py',  flags => <-I -B>   },
    perl   => { program => 'perl',    file => 'perl-worker.pl',    flags => ()        },
    raku   => { program => 'raku',    file => 'raku-worker.raku',  flags => ()        },
    javascript => { program => 'node', file => 'javascript-worker.mjs', flags => ()   },
);

#| The worker files, from the installed distribution or the checkout.
sub worker-file(Str $language --> IO::Path) is export {
    %?RESOURCES{"workers/{%WORKERS{$language}<file>}"}.IO;
}

sub worker-digest(Str $language --> Str) is export { digest-of-file(worker-file($language)) }

sub program-for(Str $language --> IO::Path) is export {
    on-path(%WORKERS{$language}<program>)
        // stop-with('RUNTIME_MISSING', phrase('provider.this-operation-runs-on-which', :$language), runtime => $language);
}

sub on-path(Str $program) is export {
    %*ENV<PATH>.split(':').map(*.IO.add($program)).first({ .f and .x });
}

sub sandbox-program() is export { on-path('bwrap') }

#| What is recorded beside a result: a check inside the sandbox is not the
#| same evidence as one outside it.
sub isolation(--> Str) is export { sandbox-program() ?? 'bwrap, no network' !! phrase('provider.separate-process-only') }

#| Ask a worker one question and take its one answer.
sub ask-worker(Str $language, Str $operation, @inputs, IO::Path :$code, :%sources) is export {
    my $answer = ask-worker-many($language, $operation, [@inputs,], :$code, :%sources)[0];
    stop-with($answer<error>, $answer<message> // phrase('provider.the-worker-refused')) if $answer<error>;
    $answer<result>;
}

#| Ask many questions in one run.  Each answer is { result } or { error }.
#|   code      a folder the worker may read, with an upstream release in it
#|   sources   the text of an operation that travels with srcpans
sub ask-worker-many(Str $language, Str $operation, @many, IO::Path :$code, :%sources --> List) is export {
    my $program = program-for($language);
    my @command = |sandbox-around($language, $program, $code),
                  $program.Str, |%WORKERS{$language}<flags>, worker-file($language).Str,
                  |($code ?? $code.Str !! ());
    my $question = to-json({ :$operation, :@many, |(:%sources if %sources) }, :!pretty);
    my %ended    = run-bounded(@command, $question, seconds => WORKER-SECONDS, env => worker-environment());
    my @answers  = read-answer($language, %ended)<answers>.list;
    stop-with('ADAPTER_FAILED', phrase('provider.the-worker-did-not-answer', :$language)) if @answers != @many;
    @answers.List;
}

sub read-answer(Str $language, %ended) {
    stop-with('UNASSESSED', phrase('provider.the-worker-took-longer-than', :$language, seconds => WORKER-SECONDS)) if %ended<timed-out>;
    stop-with('ADAPTER_FAILED', phrase('provider.the-worker-gave-back-too', :$language)) if %ended<flooded>;
    stop-with(
        'ADAPTER_FAILED',
        phrase('provider.the-worker-stopped', :$language, why => first-words(%ended<err>)),
        log => %ended<err>.substr(0, 2000),
    ) if %ended<exit>;

    my $answer = try read-json(%ended<out>, what => phrase('provider.the-worker-answer-by-name-too', :$language));
    stop-with('ADAPTER_FAILED', phrase('provider.the-worker-answer-by-name', :$language)) unless $answer ~~ Associative;
    $answer;
}

#| The first line of an error that says something.
sub first-words(Str $said --> Str) { $said.lines.first({ .trim and not .contains('SORRY' | 'Earlier failure') }) // phrase('provider.it-did-not-say-why') }

#| Run a command with its input, for so long and so much output.
sub run-bounded(@command, Str $input, Int :$seconds!, :$cwd = $*CWD, :%env = clean-environment() --> Hash) is export {
    my $process = Proc::Async.new(|@command, :w);
    my ($out, $err, $flooded) = '', '', False;
    my $keep = -> $text, $so-far is rw {
        $so-far ~= $text if $so-far.chars < MAX-WORKER-BYTES;
        if $so-far.chars >= MAX-WORKER-BYTES { $flooded = True; $process.kill(SIGKILL) }
    };
    $process.stdout.tap({ $keep($_, $out) });
    $process.stderr.tap({ $keep($_, $err) });

    my $ending = $process.start(:$cwd, ENV => %env);
    await $process.ready;
    try await $process.write($input.encode);
    $process.close-stdin;

    await Promise.anyof($ending, Promise.in($seconds));
    my $timed-out = $ending.status ~~ Planned;
    $process.kill(SIGKILL) if $timed-out;
    my $exit = try (await $ending).exitcode;
    %( :$out, :$err, :$flooded, :$timed-out, exit => $exit // 1 );
}

#| No tokens, keys or proxies: only what finding a program takes.
sub clean-environment(--> Hash) is export {
    %*ENV<PATH HOME LANG RAKULIB PERL5LIB>:p.grep(*.value.defined).hash;
}

my constant CACHE = '/tmp/srcpans-cache';

#| Raku keeps compiled code in the first library it is told of.  In the
#| sandbox that is a folder in the sandbox's own /tmp, gone when it ends.
sub with-a-cache(Str $libraries --> Str) is export {
    sandbox-program() ?? ("file#{CACHE}", $libraries || Empty).join(',') !! $libraries;
}

sub cache-folder(--> List) is export { ('--dir', CACHE) }

#| A worker gets installed libraries only: a checkout's compile cache would
#| need writing to, and it has nothing a worker needs.
sub worker-environment(--> Hash) {
    my %env = clean-environment();
    %env<RAKULIB> = with-a-cache((%env<RAKULIB> // '').split(',').grep(*.starts-with('inst#')).join(','));
    %env;
}

sub sandbox-around(Str $language, IO::Path $program, $code --> List) {
    my $bwrap = sandbox-program();
    return () without $bwrap;
    my @limits = on-path('prlimit') ?? ('prlimit', "--cpu={WORKER-SECONDS}", "--as={MAX-WORKER-MEMORY}", "--fsize={MAX-WORKER-BYTES}", '--') !! ();

    my @readable = |(</usr /lib /lib64 /bin>), home-of($program), worker-file($language).parent.Str,
                   |library-folders($language), |($code ?? $code.Str !! ());
    (
        |@limits, $bwrap.Str, |(<--unshare-net --unshare-pid --unshare-ipc --die-with-parent --new-session --dev /dev --proc /proc --tmpfs /tmp>), |cache-folder(),
        |@readable.unique.grep(*.IO.e).map({ |('--ro-bind', $_, $_) }),
    ).flat.List;
}

#| Where a language keeps itself: two folders above its program, wherever a
#| version manager put it.  A shim's versions sit beside it.
sub home-of(IO::Path $program --> Str) {
    $program.resolve.parent.parent.Str;
}

#| Where each language's installed libraries are, to be read and no more.
sub library-folders(Str $language --> List) is export {
    my @raku = (%*ENV<RAKULIB> // '').split(',').map(*.subst(/^ [inst | file] '#' /, ''));
    my @perl = (%*ENV<PERL5LIB> // '').split(':');
    my @all  = |@raku, |@perl, |($*HOME.add('.raku').Str if $language eq 'raku');
    @all.grep(*.starts-with('/')).List;
}
