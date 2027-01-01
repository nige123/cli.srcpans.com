# Copyright Nige Ltd. Author: Nigel Hamilton.
# What a team may ask for before new software is adopted, beyond its tests:
# a publisher they named, or a signed check by somebody they trust.  Nothing
# is asked until their trust list asks, and what already runs is left alone.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Proof::Book;
use SRCPANS::Proof::Pack;
use SRCPANS::Proof::Release;
use SRCPANS::Signing::Published;
use SRCPANS::Signing::Publisher;
use SRCPANS::Signing::Trust;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Proof::Assurance;

#| A check for each thing asked for, like any other check of a trial.
sub assurance-checks($project, $catalogue, %binding --> List) is export {
    my $trust = SRCPANS::Signing::Trust.load(project => $project.folder);
    my @checks;
    @checks.push(publisher-check(%binding<provider>, $trust)) if $trust.wants('publisher') and %binding<provider><artefact>;
    @checks.push(evidence-check($catalogue, %binding, $trust)) if $trust.wants('evidence');
    @checks.List;
}

sub publisher-check(%provider, $trust --> Hash) {
    my %found = publisher-of-kept(%provider, :$trust);
    as-a-check('publisher', %found<finding>, %found<why>);
}

#| A claim about this very software and this very promise, that stands.
sub evidence-check($catalogue, %binding, $trust --> Hash) {
    my $book    = SRCPANS::Proof::Book.new(pack => kept-pack(), :$trust);
    my %promise = published-promise($catalogue.wanted-recipe(%binding<recipe>));
    my $record  = digest-of-text(record-bytes(provider-record(%binding<provider>)).decode);
    my @said    = $book.uses-of(%promise<invariant_id>, revision => %promise<revision>)<implementations>.grep(*<provider> eq $record);
    return as-a-check('evidence', 'valid_trusted', phrase('proof.evidenced')) if @said.first(*<standing> eq 'evidenced');
    my $failed = @said.first(*<standing> eq 'failed' | 'withdrawn');
    return as-a-check('evidence', 'invalid', $failed<why>) with $failed;
    as-a-check('evidence', 'absent', @said ?? @said[0]<why> !! phrase('proof.no-claim'));
}

#| What is known to be wrong fails.  What is not known is never a pass.
sub as-a-check(Str $name, Str $finding, Str $why --> Hash) {
    my $outcome = do given $finding {
        when 'valid_trusted'               { 'pass'       }
        when 'invalid' | 'valid_untrusted' { 'fail'       }
        default                            { 'unassessed' }
    };
    %( :$name, required => True, :$outcome, :$finding, :$why, passed => +($outcome eq 'pass'), failed => +($outcome eq 'fail'), |(discrepancy => { words => $why } if $outcome eq 'fail') );
}
