# Copyright Nige Ltd. Author: Nigel Hamilton.
# What to do about a change that somebody prepared: keep what runs, or go on.
# Everything said is worked out from the trial, the lock and the signed
# statements on this machine.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Change::Workspace;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Proof::Decision;

#| One for each operation with a change prepared against what it uses now.
sub decisions-for($project, $book --> List) is export {
    $project.lock<bindings>.sort(*.key).map({ decision-on($project, $book, .key, .value) }).grep(*.defined).List;
}

sub decision-on($project, $book, Str $name, %binding) {
    my $work      = SRCPANS::Change::Workspace.for-operation($project, $name);
    my $candidate = $work.kept('candidate') // return Nil;
    return Nil if canonical($candidate<proposed>) eq canonical(%binding);
    my $trial     = $work.kept('evidence');
    my $is-of-it  = ($trial.defined and $trial<candidate> eq digest-of($candidate));
    my $outcome   = $is-of-it ?? $trial<outcome> !! 'unassessed';
    %(
        operation => $name,
        advice    => advice-on($outcome),
        now       => %( %binding<provider><title version language>:p ),
        proposed  => %( $candidate<proposed><provider><title version language>:p ),
        :$outcome,
        why       => $is-of-it ?? reasons-in($trial) !! [phrase('proof.not-tried')],
        signature => signature-on($book, $candidate<proposed><provider>),
        others    => others-relying($book, %binding<promise><publisher>, %binding<promise><consumer>, %binding<provider>).Array,
        promise   => %binding<promise><consumer>,
    );
}

sub advice-on(Str $outcome --> Str) {
    given $outcome {
        when 'fail' { 'keep' }
        when 'pass' { 'compare' }
        default     { 'investigate' }
    }
}

#| Each check that failed, with the smallest example there is of it.
sub reasons-in($trial --> Array) {
    $trial<checks>.grep({ .<required> and .<outcome> ne 'pass' }).map({ .<discrepancy><words> // .<why> // .<name> }).unique.Array;
}

#| Whether the proposal is signed, which says who made it and not that it works.
sub signature-on($book, %provider --> Str) {
    my $claim = $book.statements.first({ .<kind> eq 'implementation' and describes($book, .<subject>, %provider) });
    $claim.defined ?? $claim<finding> !! 'absent';
}

sub describes($book, Str $digest, %provider --> Bool) {
    my $record = $book.pack.document($digest) // return False;
    return $record<source><sha256> eq %provider<digest> if %provider<digest> and $record<source>;
    $record<id> eq %provider<id> and $record<version> eq %provider<version>;
}

#| The other projects that rely on the same promise, and whether they run the
#| same software.
sub others-relying($book, Str $promise, Str $ours, %provider --> List) {
    $book.uses-of($promise)<consumers>.grep({ .<local_promise><invariant_id> ne $ours }).map({
        %( consumer => .<consumer>, standing => .<standing>, same_software => describes($book, .<provider>, %provider), target => .<target> // Nil );
    }).List;
}
