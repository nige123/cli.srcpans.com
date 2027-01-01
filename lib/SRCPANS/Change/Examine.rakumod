# Copyright Nige Ltd. Author: Nigel Hamilton.
# Tests a candidate: the recipe's cases, the contract's guarantees, what is
# in use today, and the project's own linked tests with the candidate in.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Contract;
use SRCPANS::Home;
use SRCPANS::Project;
use SRCPANS::Project::Intent;
use SRCPANS::Provider::Adapter;
use SRCPANS::Provider::Worker;
use SRCPANS::Provider::Runtime;
use SRCPANS::Change::Prepare;
use SRCPANS::Evidence::Trial;
use SRCPANS::Proof::Assurance;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Change::Examine;

sub examine($project, $catalogue, Str $name, Str :$against = 'locked' --> Hash) is export {
    my ($work, $candidate) = current-candidate($project, $name);
    my %binding = $candidate<proposed>;
    my @checks  = |provider-checks($project, $catalogue, $work, $candidate, $against), promise-check($work, %binding<promise>), |assurance-checks($project, $catalogue, %binding);

    $work.keep('evidence', {
        schema => 'srcpans.trial/1', binding => $name, outcome => overall(@checks), :@checks, candidate => digest-of($candidate),
        provider => %binding<provider><id>, adapter => %binding<provider><adapter_identity>, promise => %binding<promise>,
        ran_at => DateTime.now(:0timezone).truncated-to('second').Str, isolation => isolation(),
        environment => { os => "{$*KERNEL.name} {$*KERNEL.arch}", raku => raku-in-use() },
        attested_by => 'this machine',
    });
}

#| An operation that acts on the world is not tried here: its recipe's own
#| published evidence stands in, and is named as that.
sub provider-checks($project, $catalogue, $work, $candidate, $against --> List) {
    my %binding  = $candidate<proposed>;
    my $contract = SRCPANS::Contract.from-record(%binding<contract>);
    my %recipe   = $catalogue.wanted-recipe(%binding<recipe>);
    return (published-evidence($catalogue, %recipe, %binding<provider>),) if $contract.effects or not %recipe<cases>;

    my %provider = %binding<provider>;
    my %where    = %provider<artefact> ?? (artefact => kept-artefact(%provider<artefact>)) !! ();
    my $trial    = SRCPANS::Evidence::Trial.new(:$contract, :%provider, cases => %recipe<cases>, project => $work.tree, |%where);
    $trial.checks(reference => reference-for($project, $catalogue, %recipe, $candidate, $against));
}

sub published-evidence($catalogue, %recipe, %provider --> Hash) {
    my %mix = $catalogue.working-way(%recipe, %provider<id>);
    return omitted('published-evidence', phrase('change.the-catalogue-has-no-current', id => %provider<id>)) unless %mix<evidence>;
    %(
        name     => 'published-evidence',
        required => True,
        outcome  => 'pass',
        passed   => %mix<evidence><passed>,
        failed   => 0,
        ran_at   => %mix<evidence><ran_at>,
    );
}

#| What to compare with: what is in use, else the recipe's reference.
sub reference-for($project, $catalogue, %recipe, $candidate, Str $against) {
    my $locked   = $against eq 'locked' ?? $candidate<previous> !! Nil;
    my $provider = $locked.defined ?? $locked<provider> !! $catalogue.provider(%recipe<reference> // '');
    return Nil without $provider;
    return Nil if $provider<id> eq $candidate<proposed><provider><id> ne 'local';

    my %where = project => $project.folder;
    CATCH { when X::SRCPANS { return %( unavailable => .message, :$provider ) } }
    %where<artefact> = kept-artefact($provider<artefact>) if $provider<artefact>;
    program-for(adapter-named($provider<adapter>)<language>);
    %( :$provider, :%where );
}

#| The project's own words on it: iz4 runs the tests that name the promise.
#| One that rests on its recipe touches no promise by name, so every linked test
#| must still pass with it in.
sub promise-check($work, %promise --> Hash) {
    my $promise = %promise<consumer>;
    return omitted('promise', phrase('change.the-candidate-folder')) unless $work.is-as-staged;
    my %gate = gate-on($work.tree);
    my $on-recipe = rests-on-recipe(%promise);
    my @runs = (%gate<checks> // []).grep({ $on-recipe or $promise eq any(.<invariants>.list) });
    return nothing-linked($promise) if $on-recipe and not @runs and (%gate<outcome> // 'unassessed') ne 'unassessed';
    return omitted('promise', %gate<reason> // phrase('change.iz4-ran-no-test', :$promise)) unless @runs;

    my @bad = ($on-recipe ?? blamed-fairly($work, @runs) !! @runs).grep(*<outcome> ne 'passed');
    my $outcome = @bad ?? (@bad.first(*<outcome> eq 'failed') ?? 'fail' !! 'unassessed') !! 'pass';
    %( name => 'promise', required => True, :$outcome, passed => @runs - @bad, failed => +@bad.grep(*<outcome> eq 'failed'),
       :$promise, tests => @runs.map(*<file>).Array, stage => stage-from(%gate<protection>{$promise}), gate => %gate<outcome>, proposal => %gate<proposal_digest>,
       |(what-went-wrong(@bad.first(*<outcome> eq 'failed') // @bad[0]) if @bad) );
}

#| For a candidate that touches none of the project's promises, a test that
#| fails without it too says nothing about it.  Each failure is tried again on
#| the project as it is; only one that passes there is the candidate's doing.
#| A promise the candidate is for is never excused so: its test may well fail
#| before, because what it tests is not there yet.
sub blamed-fairly($work, @runs --> List) {
    my @failed = @runs.grep(*<outcome> eq 'failed').map(*<file>);
    return @runs.List unless @failed;
    my %before = gate-on($work.lay-out-before(@runs.map(*<file>).grep({ $_ eq none(@failed) }).List));
    my @anyway = (%before<checks> // []).grep(*<outcome> eq 'failed').map(*<file>);
    my $count  = +@failed.grep({ $_ eq any(@anyway) });
    @runs.map({ .<file> eq any(@anyway) && .<outcome> eq 'failed' ?? %( |$_, outcome => 'unassessed', anyway => $count ) !! $_ }).List;
}

sub nothing-linked(Str $promise --> Hash) {
    %( name => 'promise', required => True, outcome => 'pass', passed => 0, failed => 0, :$promise, why => phrase('change.no-linked-tests') );
}

#| A test that could not start says nothing about the candidate, and is never
#| told as one that failed.
sub what-went-wrong(%run --> Hash) {
    my $detail = %run<detail> // '';
    return %( discrepancy => { words => phrase('change.does-not-pass', file => %run<file>), log => $detail } ) if %run<outcome> eq 'failed';
    return %( why => phrase('change.fails-anyway', file => %run<file>, more => %run<anyway> > 1 ?? " and {%run<anyway> - 1} more" !! ''), log => $detail ) if %run<anyway>;
    %( why => phrase('change.could-not-be-run', file => %run<file>, why => $detail.lines.head // '').trim, log => $detail );
}

#| iz4's gate calls an established promise solid.  Nothing else decides it.
sub stage-from($protection --> Str) { ($protection // '') eq 'solid' ?? 'established' !! 'exploring' }
