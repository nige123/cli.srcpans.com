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
use SRCPANS::Change::Baseline;
use SRCPANS::Change::Prepare;
use SRCPANS::Change::Workspace;
use SRCPANS::Evidence::Trial;
use SRCPANS::Proof::Assurance;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Change::Examine;

#| The project's linked tests as they go here, before anything is tried in it.
sub baseline-of($project --> Hash) is export {
    governing-intent($project.folder);
    my $tree = SRCPANS::Change::Workspace.for-the-project($project).lay-out-before;
    my %gate = gate-on($tree);
    my @runs = (%gate<checks> // []).list;
    %(
        schema   => 'srcpans.baseline/1', revision => $project.head, ran_at => DateTime.now(:0timezone).truncated-to('second').Str, isolation => isolation(),
        reason   => %gate<reason> // Nil, |counted(@runs),
        not_run  => @runs.grep(*<outcome> ne 'passed' | 'failed').map({ %( file => .<file>, why => (.<detail> // '') ) }).Array,
        failures => failures-as-it-is($tree, @runs.grep(*<outcome> eq 'failed')).Array,
    );
}

sub examine($project, $catalogue, Str $name, Str :$against = 'locked' --> Hash) is export {
    my ($work, $candidate) = current-candidate($project, $name);
    my %binding = $candidate<proposed>;
    my @checks  = |provider-checks($project, $catalogue, $work, $candidate, $against), promise-check($project, $work, $candidate), |assurance-checks($project, $catalogue, %binding);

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

#| The project's own words on it: iz4 runs every linked test with the
#| candidate in.  Those that name the promise it must keep have to pass.  Any
#| other that fails is compared with the project as it is.
sub promise-check($project, $work, $candidate --> Hash) {
    my %promise = $candidate<proposed><promise>;
    my $promise = %promise<consumer>;
    return omitted('promise', phrase('change.the-candidate-folder')) unless $work.is-as-staged;
    my %gate = gate-on($work.tree);
    my @runs = (%gate<checks> // []).list;
    my $on-recipe = rests-on-recipe(%promise);
    return nothing-linked($promise) if $on-recipe and not @runs and (%gate<outcome> // 'unassessed') ne 'unassessed';
    my @own = @runs.grep({ $promise eq any(.<invariants>.list) });
    return omitted('promise', %gate<reason> // phrase('change.iz4-ran-no-test', :$promise)) unless $on-recipe ?? @runs !! @own;

    my %facts = name => 'promise', required => True, :$promise, tests => ($on-recipe ?? @runs !! @own).map(*<file>).Array,
                stage => stage-from(%gate<protection>{$promise}), gate => %gate<outcome>, proposal => %gate<proposal_digest>, |counted(@runs);
    return %( |%facts, outcome => 'fail', |what-went-wrong($_) ) with @own.first(*<outcome> eq 'failed');
    my $not-run = ($on-recipe ?? @runs !! @own).first(*<outcome> ne 'passed' | 'failed');
    return %( |%facts, outcome => 'unassessed', |what-went-wrong($_) ) with $not-run;
    return %( |%facts, outcome => 'unassessed', why => phrase('baseline.changes-the-intent') ) if %gate<changes> or %gate<protections>;
    %( |%facts, |the-other-failures($project, $work, $candidate, @runs) );
}

sub counted(@runs --> Hash) { %( passed => +@runs.grep(*<outcome> eq 'passed'), failed => +@runs.grep(*<outcome> eq 'failed'), linked => +@runs ) }

#| What the failures of tests for other promises mean for this candidate.
sub the-other-failures($project, $work, $candidate, @runs --> Hash) {
    my @failed = @runs.grep(*<outcome> eq 'failed');
    return %( outcome => 'pass' ) unless @failed;
    my @compared = compared-with-before($work, $candidate, @failed);
    with @compared.first(*<finding> eq 'broken') {
        return %( outcome => 'fail', compared => @compared.Array, discrepancy => %( words => "{.<file>}: {.<why>}", log => .<with><words>.join("\n") ) );
    }
    with @compared.first(*<finding> ne 'same') { return %( outcome => 'unassessed', compared => @compared.Array, why => "{.<file>}: {.<why>}" ) }
    %(
        outcome  => 'limited',
        compared => @compared.Array,
        why      => phrase('baseline.failed-before', count => +@failed, linked => +@runs),
        scope    => limited-scope($project, @compared, passed => +@runs.grep(*<outcome> eq 'passed'), linked => +@runs),
    );
}

sub nothing-linked(Str $promise --> Hash) {
    %( name => 'promise', required => True, outcome => 'pass', passed => 0, failed => 0, :$promise, why => phrase('change.no-linked-tests') );
}

#| A test that could not start says nothing about the candidate, and is never
#| told as one that failed.
sub what-went-wrong(%run --> Hash) {
    my $detail = %run<detail> // '';
    return %( discrepancy => { words => phrase('change.does-not-pass', file => %run<file>), log => $detail } ) if %run<outcome> eq 'failed';
    %( why => phrase('change.could-not-be-run', file => %run<file>, why => $detail.lines.head // '').trim, log => $detail );
}

#| iz4's gate calls an established promise solid.  Nothing else decides it.
sub stage-from($protection --> Str) { ($protection // '') eq 'solid' ?? 'established' !! 'exploring' }
