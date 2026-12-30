# Copyright Nige Ltd. Author: Nigel Hamilton.
# What the project says it is for, asked of the official iz4 tool.  srcpans
# reads its JSON and keeps no parser, signature or approval of its own.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Provider::Worker;
use SRCPANS::Home;

unit module SRCPANS::Project::Intent;

#| Which IZ4 governs this folder, or how it fails to.
sub governing-intent(IO::Path $project --> Hash) is export {
    my %found = ask-iz4($project, <discover --json>, schema => 'iz4-discover/3');
    unless %found<present> {
        stop-with('IZ4_REQUIRED', 'This project has not said what it is for. Start its IZ4 before it adopts anything.',
            next => { action => 'init', human_input => ['purpose', 'people'] });
    }
    unless %found<valid> {
        stop-with('IZ4_INVALID', "{%found<file>} cannot be read: {(%found<errors>.list.head // 'see iz4 check').&in-a-line}", file => %found<file>);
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

#| Put the staged candidate to iz4's own gate, away from the network and
#| able to write only to its own folder.
sub gate-on(IO::Path $tree --> Hash) is export {
    my @command = |around-the-gate($tree), 'iz4', <gate --staged --json --enforce>.Slip;
    my %ended   = run-bounded(@command, '', seconds => patience(), cwd => $tree, env => gate-environment($tree));
    return unassessed("the linked tests took longer than {patience()} seconds") if %ended<timed-out>;

    my $gate = try read-json(%ended<out>, what => "iz4's answer");
    return unassessed('iz4 gave no answer that could be read') unless is-a-gate-answer($gate);
    return unassessed("iz4's answer and its exit code disagree") if $gate<exit_code> != %ended<exit>;
    $gate;
}

sub unassessed(Str $reason --> Hash) { %( outcome => 'unassessed', :$reason ) }

sub is-a-gate-answer($gate --> Bool) {
    return False unless $gate ~~ Associative;
    ($gate<schema> // '') eq 'iz4-gate/3';
}

#| SRCPANS_GATE_SECONDS can make the wait shorter, never longer.
sub patience(--> Int) { min(GATE-SECONDS, (%*ENV<SRCPANS_GATE_SECONDS> // GATE-SECONDS).Int) }

sub around-the-gate(IO::Path $tree --> List) {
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

sub gate-environment(IO::Path $tree --> Hash) {
    %( |clean-environment(), RAKULIB => with-a-cache(%*ENV<RAKULIB> // ''), SRCPANS_HOME => srcpans-home.Str, SRCPANS_PROJECT => $tree.Str );
}

sub ask-iz4(IO::Path $project, @words, Str :$schema! --> Hash) {
    stop-with('TOOL_UNAVAILABLE', 'The iz4 tool is not installed here. Get it from https://iz4.you and try again.') without on-path('iz4');
    my %ended = run-bounded(['iz4', |@words], '', seconds => IZ4-SECONDS, cwd => $project);
    stop-with('UNASSESSED', "iz4 {@words[0]} took too long to answer.") if %ended<timed-out>;

    my $answer = try read-json(%ended<out>, what => "iz4's answer");
    stop-with('TOOL_UNAVAILABLE', "iz4 {@words[0]} gave no answer that could be read.", log => %ended<err>.substr(0, 300)) unless $answer ~~ Associative;
    return $answer if ($answer<schema> // '') eq $schema;
    stop-with('IZ4_INVALID', "iz4 could not read this project's IZ4: {$answer<error><message> // 'run iz4 check'}.") if $answer<error>;
    stop-with('UNSUPPORTED_CONTRACT', "This srcpans reads $schema; this iz4 speaks {$answer<schema> // 'something else'}.");
}
