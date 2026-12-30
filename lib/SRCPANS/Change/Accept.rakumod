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
use SRCPANS::Change::Prepare;
use SRCPANS::Change::Review;
use SRCPANS::Change::Workspace;
use SRCPANS::Rights;

unit module SRCPANS::Change::Accept;

sub accept-change($project, $catalogue, Str $id --> Hash) is export {
    one-at-a-time $project, {
        my %kept = kept-change($project, $id);
        check-still-true($project, $catalogue, %kept);
        check-promise-is-established(%kept<evidence><checks>, %kept<change><proposed><promise><consumer>);
        my $reviewer = approving-reviewer($project, %kept<change><id>);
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
    stale('the reviewed change was altered') unless is-unaltered(%kept);

    my %now = $project.picture(promise => %change<proposed><promise><consumer>);
    my $moved = %now.keys.sort.first({ canonical(%now{$_}) ne canonical(%change<base>{$_}) });
    stale("the project's $moved changed after the review") with $moved;
    check-provider-is-as-reviewed($catalogue, %change<proposed>, $project);
}

sub check-provider-is-as-reviewed($catalogue, %proposed, $project) {
    my %provider = %proposed<provider>;
    stale('the adapter changed after the review') if adapter-identity(%provider<adapter>) ne %provider<adapter_identity>;
    return if %provider<kind> eq 'local';

    my $listed = $catalogue.provider(%provider<id>);
    stale("{%provider<title>} is no longer in the catalogue") without $listed;
    stale("{%provider<title>} changed after the review") if $listed<version> ne %provider<version> or canonical($listed<artefact> // {}) ne canonical(%provider<artefact> // {});
    stale("the permissions for {%provider<title>} changed after the review") if canonical($listed<rights>) ne canonical(%proposed<rights>);
    stale("this project no longer permits running {%provider<title>}") unless may('run', %proposed<rights>, $project.policy);
    kept-artefact(%provider<artefact>) if %provider<artefact>;
}

sub stale(Str $why) {
    stop-with('STALE_REVIEW', "The approval no longer fits: $why. Test and review it again.", next => { action => 'test' });
}

#| The IZ4 is the one that was tested, so what iz4 said of it then still holds.
sub check-promise-is-established(@checks, Str $promise) {
    return if (@checks.first(*<name> eq 'promise')<stage> // '') eq 'established';
    stop-with('PROMISE_EXPLORING', "$promise is still being explored. A person agrees its words with: iz4 establish $promise", promise => $promise, next => { action => 'establish-promise', :$promise });
}

sub put-into-use($project, %kept, Str $reviewer --> Hash) {
    my %change   = %kept<change>;
    my %contents = %kept<candidate><contents>;
    write-all-or-none($project, %contents);

    my %decision = schema => 'srcpans.decision/1', change => %change<id>, binding => %change<binding>, :$reviewer,
                   decided_at => DateTime.now(:0timezone).truncated-to('second').Str, files => %contents.keys.sort.Array;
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
            stop-with('TOOL_UNAVAILABLE', "The change could not be written, and {@stuck.join(', ')} could not be put back. Restore from Git: git checkout -- {@stuck.join(' ')}") if @stuck;
            stop-with('TOOL_UNAVAILABLE', 'The change could not be written, so everything is as it was. Check that the project folder can be written to, then accept it again.');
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
    my $previous = %change<previous> // stop-with('INVALID_ARGUMENT', "{%change<binding>} was new in that change, so there is nothing before it to go back to.");
    my $name     = %change<binding>;
    unless canonical($project.binding($name) // {}) eq canonical(%change<proposed>) {
        stop-with('STALE_REVIEW', "$name has changed again since then. Roll back the latest change first.");
    }
    check-permission('run', %( |$previous<provider>, rights => $previous<rights> ), $project.policy);
    kept-artefact($previous<provider><artefact>) if $previous<provider><artefact>;

    my %intent  = governing-intent($project.folder);
    my $promise = promise-named(%intent, $previous<promise><consumer>) // stop-with('PROMISE_REQUIRED', "{$previous<promise><consumer>} is no longer one of this project's promises.");
    my %binding = |$previous, promise => %( |$previous<promise>, consumer_digest => $promise<digest> );
    my %lock    = $project.lock;
    %lock<bindings>{$name} = %binding;
    keep-candidate($project, $name, %( 'srcpans.lock' => pretty-json(%lock) ~ "\n", |earlier-code($project, %binding<provider>) ), %binding, {});
}

#| Code of the project's own comes back as it was approved.
sub earlier-code($project, %provider --> Hash) {
    return {} unless %provider<file>;
    my $kept = private-folder('changes').dir(test => *.ends-with('.json')).map({ read-json-file($_) })
        .first({ .<project> eq $project.key and digest-of-text(.<candidate><contents>{%provider<file>} // '') eq %provider<digest> });
    stop-with('ARTEFACT_MISSING', "The earlier {%provider<file>} is not kept on this machine. Bring it back from Git.") without $kept;
    %( %provider<file> => $kept<candidate><contents>{%provider<file>} );
}
