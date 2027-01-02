# Copyright Nige Ltd. Author: Nigel Hamilton.
# What the project says it is for, asked of the official iz4 tool.  srcpans
# reads its JSON and keeps no parser, signature or approval of its own.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Provider::Worker;
use SRCPANS::Home;
use SRCPANS::Project;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Project::Intent;

#| Which IZ4 governs this folder, or how it fails to.
sub governing-intent(IO::Path $project --> Hash) is export {
    my %found = ask-iz4($project, <discover --json>, schema => 'iz4-discover/3');
    unless %found<present> {
        stop-with('IZ4_REQUIRED', phrase('project.this-project-has-not-said'),
            next => { action => 'init', human_input => ['purpose', 'people'] });
    }
    unless %found<valid> {
        stop-with(
            'IZ4_INVALID',
            phrase('project.cannot-be-read', file => %found<file>, why => ((%found<errors>.list.head // 'see iz4 check').&in-a-line)),
            file => %found<file>,
        );
    }
    %found;
}

sub in-a-line($error --> Str) { $error ~~ Associative ?? ($error<message> // $error.values.join(' ')) !! ~$error }

#| One of the project's own promises, by its whole name.
sub promise-named(%intent, Str $id) is export {
    %intent<invariants>.grep({ not .<foundation> }).first(*<id> eq $id);
}

sub own-promises(%intent --> List) is export {
    %intent<invariants>.grep({ not .<foundation> }).List;
}

#| The promise something in use was approved under, with the words the project
#| has for it now.  One that rests on its recipe has no words here to change.
sub promise-as-it-is(%intent, %promise --> Hash) is export {
    return %promise if rests-on-recipe(%promise);
    my $now = promise-named(%intent, %promise<consumer>)
        // stop-with('PROMISE_REQUIRED', phrase('change.is-no-longer-one', consumer => %promise<consumer>));
    %( |%promise, consumer_digest => $now<digest> );
}

#| The project's own promises that its linked tests kept just now.  iz4 runs
#| them; one with no test, or that failed, is not here.
sub promises-that-hold(IO::Path $project --> Hash) is export {
    governing-intent($project);
    my %said = ask-iz4($project, <status --recheck --json>, schema => 'iz4-status/1', seconds => patience($project));
    %said<invariants>.grep({ .<mark> eq 'held' }).map({ .<id> => True }).hash;
}

#| How each of the project's own promises went when iz4 ran their tests just
#| now, shut in as the gate is.  A test is the project's own code, so it has no
#| network and sees none of the files in @hide, which are the signer's.  One
#| that no test names was not checked, and is skipped.
sub how-promises-went(IO::Path $project, :@hide --> Hash) is export {
    my @shut-in = around-the-gate($project);
    my @masks   = @shut-in ?? @hide.map({ |('--ro-bind', '/dev/null', .Str) }) !! ();
    my %ended   = run-bounded([|@shut-in, |@masks, 'iz4', |<status --recheck --json>], '', seconds => patience($project), cwd => $project, env => gate-environment($project));
    my $said    = try read-json(%ended<out>, what => "iz4's answer");
    stop-with('UNASSESSED', phrase('project.iz4-took-too-long', command => 'status')) if %ended<timed-out>;
    stop-with('UNASSESSED', phrase('project.iz4-gave-no-answer'), log => %ended<err>.substr(0, 300)) unless $said ~~ Associative and ($said<schema> // '') eq 'iz4-status/1';
    $said<invariants>.grep({ not .<foundation> }).map({ .<id> => (.<mark> eq 'held' ?? 'passed' !! .<mark> eq 'broken' ?? 'failed' !! 'skipped') }).hash;
}

#| Put the staged candidate to iz4's own gate, away from the network and
#| able to write only to its own folder.
sub gate-on(IO::Path $tree --> Hash) is export {
    my @command = |around-the-gate($tree), 'iz4', <gate --staged --json --enforce>.Slip;
    my %ended   = run-bounded(@command, '', seconds => patience($tree), cwd => $tree, env => gate-environment($tree));
    return unassessed(phrase('project.the-linked-tests-took-longer', seconds => patience($tree))) if %ended<timed-out>;

    my $gate = try read-json(%ended<out>, what => "iz4's answer");
    return unassessed(phrase('project.iz4-gave-no-answer')) unless is-a-gate-answer($gate);
    return unassessed(phrase('project.iz4-answer-and-its-exit')) if $gate<exit_code> != %ended<exit>;
    $gate;
}

sub unassessed(Str $reason --> Hash) { %( outcome => 'unassessed', :$reason ) }

sub is-a-gate-answer($gate --> Bool) {
    return False unless $gate ~~ Associative;
    ($gate<schema> // '') eq 'iz4-gate/3';
}

#| How long this project's tests may take: its clone's own setting, or ours.
#| SRCPANS_GATE_SECONDS can make the wait shorter, never longer.
sub patience(IO::Path $project --> Int) is export {
    my $own = git($project, <config --get srcpans.testSeconds>)<out>.trim;
    stop-with('INVALID_ARGUMENT', phrase('project.test-seconds', :$own, most => MOST-GATE-SECONDS)) if $own and not is-a-wait($own);
    my $wait = $own ?? $own.Int !! GATE-SECONDS;
    min($wait, (%*ENV<SRCPANS_GATE_SECONDS> // $wait).Int);
}

sub is-a-wait(Str $said --> Bool) { so $said ~~ / ^ \d ** 1..5 $ / and 1 <= $said.Int <= MOST-GATE-SECONDS }

sub around-the-gate(IO::Path $tree --> List) is export {
    my $bwrap = sandbox-program();
    return () without $bwrap;
    my @hidden = <.ssh .gnupg .aws .netrc .config/srcpans>.map({ $*HOME.add($_) }).grep(*.d).map({ |('--tmpfs', .Str) });
    (
        $bwrap.Str, |<--ro-bind / / --dev /dev --proc /proc --tmpfs /tmp>,
        |cache-folder(), |@hidden, |libraries-in-tmp(),
        '--ro-bind', srcpans-home.Str, srcpans-home.Str,
        '--bind', $tree.Str, $tree.Str,
        |<--unshare-net --unshare-pid --die-with-parent>,
    );
}

#| The sandbox has a /tmp of its own.  Libraries kept in the real one, as
#| when iz4 checks a commit out there, are put back for reading.
sub libraries-in-tmp(--> List) {
    library-folders('raku').grep({ .starts-with('/tmp/') and .IO.d }).map({ |('--ro-bind', $_, $_) }).List;
}

sub gate-environment(IO::Path $tree --> Hash) is export {
    %( |clean-environment(), RAKULIB => with-a-cache(%*ENV<RAKULIB> // ''), SRCPANS_HOME => srcpans-home.Str, SRCPANS_PROJECT => $tree.Str );
}

sub ask-iz4(IO::Path $project, @words, Str :$schema!, Int :$seconds = IZ4-SECONDS --> Hash) {
    stop-with('TOOL_UNAVAILABLE', phrase('project.the-iz4-tool')) without on-path('iz4');
    my %ended = run-bounded(['iz4', |@words], '', :$seconds, cwd => $project);
    stop-with('UNASSESSED', phrase('project.iz4-took-too-long', command => @words[0])) if %ended<timed-out>;

    my $answer = try read-json(%ended<out>, what => "iz4's answer");
    stop-with(
        'TOOL_UNAVAILABLE',
        phrase('project.iz4-gave-no-answer-that-could-be-read', command => @words[0]),
        log => %ended<err>.substr(0, 300),
    ) unless $answer ~~ Associative;
    return $answer if ($answer<schema> // '') eq $schema;
    stop-with('IZ4_INVALID', phrase('project.iz4-could-not-read', message => ($answer<error><message> // 'run iz4 check'))) if $answer<error>;
    stop-with('UNSUPPORTED_CONTRACT', phrase('project.iz4-speaks-another-form', :$schema, theirs => ($answer<schema> // 'something else')));
}
