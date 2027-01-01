# Copyright Nige Ltd. Author: Nigel Hamilton.
# Code one project brought home, shared inside its organisation: written out
# whole as a release to approve, and laid out in the next project from one.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Contract;
use SRCPANS::Provider::Adapter;
use SRCPANS::Provider::Local;
use SRCPANS::Change::Plan;
use SRCPANS::Change::Prepare;
use SRCPANS::Project::Intent;
use SRCPANS::Registry::Papers;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Registry::OwnWork;

my constant CORE-MODULES = set <Test NativeCall Telemetry experimental strict fatal lib nqp isms>;

#| A project's own code for an operation, as a release.  Its tests stay at
#| home: only how the recipe's own checks went is told.
sub own-release-paper($project, $catalogue, Str $name, %binding --> Hash) is export {
    my %provider = %binding<provider>;
    stop-with('INVALID_ARGUMENT', phrase('registry.only-raku-is-shared', :$name)) unless %provider<adapter> eq 'raku-local';
    my $file     = file-in-project($project.folder, %provider<file>);
    stop-with('PROVIDER_CHANGED', phrase('provider.is-not-the-code', file => %provider<file>)) unless $file.f and digest-of-file($file) eq %provider<digest>;
    my $code     = $file.slurp;
    my %recipe   = $catalogue.wanted-recipe(%binding<recipe>);
    %(
        |about-the-recipe($catalogue, %recipe, 'raku'),
        provider     => %( id => 'local', title => %recipe<title>, |(%provider<version language file module routine digest>:p) ),
        requires     => ['raku'],
        dependencies => %( runtime => what-it-uses($project, $code).Array, build => [] ),
        sources      => sources-of(%provider),
        rights       => %( (%binding<rights><licence licence_url notice actions basis>:p) ),
        evidence     => evidence-of($project, $name, %binding, %recipe),
        files        => %( %provider<file> => $code ),
        |(replaces => $_ with %binding<replaced>),
    );
}

#| Where it was worked from, when somebody said.  Unsaid is uncertain.
sub sources-of(%provider --> Array) {
    my $from = %provider<origin>;
    return [%( locator => %provider<file>, revision => %provider<version>, relation => 'uncertain' ),] without $from;
    [%( locator => $from<repository>, revision => $from<commit>, path => $from<path>, symbols => [$from<symbol>], digest => $from<digest>, relation => 'translation' ),];
}

#| Every module it calls that does not come with Raku.  One that calls more
#| of its own project cannot be shared by itself.
sub what-it-uses($project, Str $code --> List) {
    my @named = $code.lines.map({ ~$0 if $_ ~~ / ^ \h* ['use' | 'need' | 'require'] \h+ (<[A..Z a..z]> <[\w:-]>*) / }).grep({ not .starts-with('v6') }).unique;
    my $ours  = @named.first({ $project.folder.add("lib/{.subst('::', '/', :g)}.rakumod").f });
    stop-with('INVALID_ARGUMENT', phrase('registry.not-alone', module => $ours)) with $ours;
    @named.grep({ $_ ∉ CORE-MODULES }).List;
}

#| How the reviewed change's own checks went.  The project's promise and its
#| tests are its own business, so they are left out.
sub evidence-of($project, Str $name, %binding, %recipe --> Hash) {
    my $kept = private-folder('changes').dir(test => *.ends-with('.json')).map({ read-json-file($_) })
        .grep({ .<project> eq $project.key and canonical(.<change><proposed>) eq canonical(%binding) }).max(*<evidence><ran_at>);
    stop-with('UNASSESSED', phrase('registry.no-evidence', :$name)) unless $kept ~~ Associative;
    my @checks = $kept<evidence><checks>.grep(*<name> ne 'promise');
    my @needed = @checks.grep(*<required>);
    %(
        passed      => @needed.map(*<passed>).sum,
        failed      => @needed.map(*<failed>).sum,
        suite       => digest-of(%recipe<cases>),
        ran_at      => $kept<evidence><ran_at>,
        environment => $kept<evidence><environment>,
        omitted     => @checks.grep(*<outcome> eq 'unassessed').map(*<name>).Array,
    );
}

#| Lay an approved release out in this project, to be tested, reviewed and
#| accepted here like any other change.
sub take-release($project, $catalogue, %release, Str $digest, Str :$as, Str :$promise --> Hash) is export {
    my %paper = %release<body>;
    stop-with('PROVIDER_CHANGED', phrase('registry.not-what-was-approved')) unless digest-of(%paper) eq $digest;
    stop-with('POLICY_REVIEW_REQUIRED', phrase('registry.waiting', standing => %release<standing>)) unless %release<standing> eq 'approved';
    my %provider = %paper<provider>;
    stop-with('INVALID_ARGUMENT', phrase('registry.has-no-files', recipe => %paper<recipe>)) unless %provider<id> eq 'local';

    my %recipe = $catalogue.wanted-recipe(%paper<recipe>);
    stop-with('PROMISE_MISMATCH', phrase('registry.another-promise')) unless %recipe<promise><digest> eq %paper<promise><digest>;
    my $name = $as // %recipe<slug>;
    my $code = checked-code($project, %paper, $project.binding($name));
    my %plan = plan-to-take($project, $catalogue, %recipe, %paper, $name, $promise);
    lay-out-candidate($project, %plan, provider-from(%paper, $digest), code => %( %provider<file> => $code ));
}

#| Exactly the one file that was approved, inside lib, and over nothing but
#| the version of it that was approved here before.
sub checked-code($project, %paper, $in-use --> Str) {
    my %provider = %paper<provider>;
    my $code     = %paper<files>{%provider<file>} // '';
    my $is-whole = (%paper<files>.elems == 1 and digest-of-text($code) eq %provider<digest>);
    stop-with('PROVIDER_CHANGED', phrase('registry.not-what-was-approved')) unless $is-whole;
    stop-with('INVALID_DOCUMENT', phrase('registry.not-in-lib', file => %provider<file>)) unless %provider<file> ~~ / ^ 'lib/' [<[\w-]>+ '/']* <[\w-]>+ '.rakumod' $ /;
    my $there = $project.folder.add(%provider<file>);
    stop-with('INVALID_ARGUMENT', phrase('registry.already-a-file', file => %provider<file>)) if $there.e and digest-of-file($there) ne any(%provider<digest>, was-ours-at(%provider<file>, $in-use));
    $code;
}

sub was-ours-at(Str $file, $in-use --> Str) {
    return '' without $in-use;
    ($in-use<provider><file> // '') eq $file ?? $in-use<provider><digest> !! '';
}

sub provider-from(%paper, Str $digest --> Hash) {
    my %provider = %paper<provider>;
    my $source   = %paper<sources>.first(*<relation> eq 'translation');
    %(
        |(%provider<id version language file module routine digest>:p),
        title            => phrase('registry.shared-title', title => %provider<title>),
        package          => %provider<file>,
        kind             => 'local',
        adapter          => 'raku-local',
        adapter_identity => adapter-identity('raku-local'),
        shared           => $digest,
        |(origin => %( repository => .<locator>, commit => .<revision>, path => .<path>, symbol => .<symbols>[0], digest => .<digest> ) with $source),
    );
}

sub plan-to-take($project, $catalogue, %recipe, %paper, Str $name, $promise --> Hash) {
    my %contract = $catalogue.ingredient(%recipe<ingredient>)<contract>;
    %(
        binding            => $name,
        :%contract,
        release            => %paper<release>,
        recipe             => SRCPANS::Contract.from-record(%contract).selector,
        target             => %paper<target>,
        promise            => map-promise($project, governing-intent($project.folder), %recipe, $name, $promise),
        rights             => %paper<rights>,
        catalogue_revision => $catalogue.revision,
        |(replaced => $_ with %paper<replaces>),
    );
}
