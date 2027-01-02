# Copyright Nige Ltd. Author: Nigel Hamilton.
# Puts an approved change into use, whole, and only while everything it was
# reviewed against is still so.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Project;
use SRCPANS::Project::Intent;
use SRCPANS::Provider::Adapter;
use SRCPANS::Change::Authority;
use SRCPANS::Change::Baseline;
use SRCPANS::Change::Prepare;
use SRCPANS::Change::Review;
use SRCPANS::Change::Workspace;
use SRCPANS::Rights;
use SRCPANS::Proof::Assurance;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Change::Accept;

sub accept-change($project, $catalogue, Str $id --> Hash) is export {
    one-at-a-time $project, {
        my %kept = kept-change($project, $id);
        check-still-true($project, $catalogue, %kept);
        check-promise-is-established(%kept<evidence><checks>, %kept<change><proposed><promise>);
        my $reviewer = approving-reviewer($project, %kept<change><id>, |(scope => scope-line($_) with %kept<change><scope>));
        put-into-use($project, %kept, $reviewer);
    };
}

#| Two people accepting at once take turns; the second finds the base moved.
sub one-at-a-time($project, &work) {
    my $turn = private-folder('turns').add($project.key).open(:w);
    LEAVE { .close with $turn }
    $turn.lock;
    work();
}

sub check-still-true($project, $catalogue, %kept) {
    my %change = %kept<change>;
    stale(phrase('change.the-reviewed-change-was-altered')) unless is-unaltered(%kept);

    my %now = $project.picture(%change<proposed><promise>);
    my $moved = %now.keys.sort.first({ canonical(%now{$_}) ne canonical(%change<base>{$_}) });
    stale(phrase('change.the-project-changed', :$moved)) with $moved;
    check-provider-is-as-reviewed($catalogue, %change<proposed>, $project);
    my $unmet = assurance-checks($project, $catalogue, %change<proposed>).first(*<outcome> ne 'pass');
    stale($unmet<why>) with $unmet;
}

sub check-provider-is-as-reviewed($catalogue, %proposed, $project) {
    my %provider = %proposed<provider>;
    stale(phrase('change.the-adapter-changed')) if adapter-identity(%provider<adapter>) ne %provider<adapter_identity>;
    return if %provider<kind> eq 'local';

    my $listed = $catalogue.provider(%provider<id>);
    stale(phrase('change.is-no-longer', title => %provider<title>)) without $listed;
    stale(phrase('change.changed-after-the-review', title => %provider<title>)) unless is-the-same-release($listed, %provider);
    stale(phrase('change.the-permissions-for-changed', title => %provider<title>)) if canonical($listed<rights>) ne canonical(%proposed<rights>);
    stale(phrase('change.this-project-no-longer-permits', title => %provider<title>)) unless may('run', %proposed<rights>, $project.policy);
    kept-artefact(%provider<artefact>) if %provider<artefact>;
}

sub stale(Str $why) {
    stop-with('STALE_REVIEW', phrase('change.the-approval-no-longer-fits', :$why), next => { action => 'test' });
}

#| The IZ4 is the one that was tested, so what iz4 said of it then still holds.
#| A recipe's own promise is its maker's, and no person here has words to agree.
sub check-promise-is-established(@checks, %promise) {
    return if rests-on-recipe(%promise);
    my $promise = %promise<consumer>;
    return if (@checks.first(*<name> eq 'promise')<stage> // '') eq 'established';
    stop-with(
        'PROMISE_EXPLORING',
        phrase('change.is-still-being-explored', :$promise),
        promise => $promise,
        next    => { action => 'establish-promise', :$promise },
    );
}

sub put-into-use($project, %kept, Str $reviewer --> Hash) {
    my %change   = %kept<change>;
    my %contents = %kept<candidate><contents>;
    write-all-or-none($project, %contents);

    my %decision = schema => 'srcpans.decision/1', change => %change<id>, binding => %change<binding>, :$reviewer,
                   decided_at => DateTime.now(:0timezone).truncated-to('second').Str, files => %contents.keys.sort.Array, |(scope => $_ with %change<scope>);
    write-json(private-folder('decisions').add("%change<id>.json"), %decision);
    %decision;
}

#| Code first and the lock last.  If any of it cannot be written, what was
#| there is put back, so the previous choice is still the one that runs.
sub write-all-or-none($project, %contents) {
    my @files  = |%contents.keys.grep(* ne 'srcpans.lock').sort, 'srcpans.lock';
    my %before = @files.map(-> $name { $name => bytes-of($project.folder.add($name)) });
    my @written;
    for @files -> $name {
        @written.push($name);
        write-whole($project.folder.add($name), %contents{$name});
    }
    CATCH {
        default {
            my @stuck = @written.grep(-> $name { not put-back($project.folder.add($name), %before{$name}) });
            stop-with('TOOL_UNAVAILABLE', phrase('change.the-change', stuck => @stuck.join(', '), paths => @stuck.join(' '))) if @stuck;
            stop-with('TOOL_UNAVAILABLE', phrase('change.the-change-could-not-be-written'));
        }
    }
}

sub bytes-of(IO::Path $file) { $file.f ?? $file.slurp(:bin) !! Nil }

#| True when the file is as it was before, whether or not it had changed.
sub put-back(IO::Path $file, $before --> Bool) {
    without $before {
        try $file.unlink;
        return not $file.e;
    }
    return True if $file.f and $file.slurp(:bin) eqv $before;
    try $file.spurt($before);
    so $file.f and $file.slurp(:bin) eqv $before;
}

#| Prepare the way back to what was in use before a change.  It is tested,
#| reviewed and approved like any other change.
sub prepare-rollback($project, Str $id --> Hash) is export {
    my %change   = kept-change($project, $id)<change>;
    my $previous = %change<previous> // stop-with('INVALID_ARGUMENT', phrase('change.was-new-in-that-change', binding => %change<binding>));
    my $name     = %change<binding>;
    unless canonical($project.binding($name) // {}) eq canonical(%change<proposed>) {
        stop-with('STALE_REVIEW', phrase('change.has-changed-again-since-then', :$name));
    }
    check-permission('run', %( |$previous<provider>, rights => $previous<rights> ), $project.policy);
    kept-artefact($previous<provider><artefact>) if $previous<provider><artefact>;

    my %intent  = governing-intent($project.folder);
    my %binding = |$previous, promise => promise-as-it-is(%intent, $previous<promise>);
    my %lock    = $project.lock;
    %lock<bindings>{$name} = %binding;
    keep-candidate($project, $name, %( 'srcpans.lock' => pretty-json(%lock) ~ "\n", |earlier-code($project, %binding<provider>) ), %binding, {});
}

#| Code of the project's own comes back as it was approved.
sub earlier-code($project, %provider --> Hash) {
    return {} unless %provider<file>;
    my $kept = private-folder('changes').dir(test => *.ends-with('.json')).map({ read-json-file($_) })
        .first({ .<project> eq $project.key and digest-of-text(.<candidate><contents>{%provider<file>} // '') eq %provider<digest> });
    stop-with('ARTEFACT_MISSING', phrase('change.the-earlier-is-not-kept', file => %provider<file>)) without $kept;
    %( %provider<file> => $kept<candidate><contents>{%provider<file>} );
}

sub is-the-same-release($listed, %provider --> Bool) {
    return False unless $listed<version> eq %provider<version>;
    canonical($listed<artefact> // {}) eq canonical(%provider<artefact> // {});
}
