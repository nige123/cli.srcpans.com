# Copyright Nige Ltd. Author: Nigel Hamilton.
# Works out what adopting a recipe would mean here, and changes nothing.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Project;
use SRCPANS::Project::Intent;
use SRCPANS::Provider::Adapter;
use SRCPANS::Rights;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Change::Plan;

sub plan-adoption($project, $catalogue, Str :$recipe!, Str :$target!, Str :$as, Str :$promise, Str :$from --> Hash) is export {
    my %recipe   = $catalogue.wanted-recipe($recipe);
    my %intent   = governing-intent($project.folder);
    my %mix      = choose-mix($catalogue, %recipe, $target, $from);
    my $name     = $as // %recipe<slug>;
    my %promise  = map-promise($project, %intent, %recipe, $name, $promise);
    my %provider = $catalogue.provider(%mix<provider>);
    check-permissive(%provider);

    my %plan =
        schema             => 'srcpans.plan/1',
        ok                 => True,
        code               => 'PLANNED',
        project_changed    => False,
        recipe             => $catalogue.contract-of(%recipe).selector,
        release            => %recipe<release>,
        :$target,
        binding            => $name,
        contract           => $catalogue.ingredient(%recipe<ingredient>)<contract>,
        :%promise,
        selected           => selection(%provider, %mix),
        alternatives       => %mix<alternatives>.map({ %( provider => .<provider>, words => .<words>, why => .<why> ) }).Array,
        rights             => %provider<rights>,
        prerequisites      => %provider<requires>,
        limits             => %provider<limits>,
        base               => $project.picture(promise => %promise<consumer>),
        catalogue_revision => $catalogue.revision,
        next               => { action => 'prepare', binding => $name };
    keep-plan(%plan);
}

sub keep-plan(%plan --> Hash) is export {
    my %whole = |%plan, id => digest-of(%plan);
    write-json(private-folder('plans').add("%whole<id>.json"), %whole);
    %whole;
}

#| A plan by its ID.  Its ID is the digest of its words, so an edited plan
#| is no longer that plan.
sub kept-plan(Str $id --> Hash) is export {
    stop-with('INVALID_ARGUMENT', phrase('change.a-plan-id')) unless $id ~~ / ^ <[0..9 a..f]> ** 64 $ /;
    my $file = private-folder('plans').add("$id.json");
    stop-with('INVALID_ARGUMENT', phrase('change.there-is-no-plan', :$id)) unless $file.f;
    checked-plan(read-json-file($file));
}

sub checked-plan(%plan --> Hash) is export {
    my $id = digest-of(%plan.grep({ .key ne 'id' | 'message' | 'outlook' }).hash);      # said about a plan, and no part of it
    stop-with('INVALID_DOCUMENT', phrase('change.this-plan-was-changed')) if $id ne (%plan<id> // '');
    %plan;
}

#| Native first, then a bridge; or the one origin that was asked for.
sub choose-mix($catalogue, %recipe, Str $target, $from --> Hash) {
    my %best = $catalogue.mix(%recipe, $target);
    my @ways = %best<provider>.defined ?? (%best, |%best<alternatives>.list) !! ();
    @ways   .= grep({ $catalogue.provider(.<provider>)<package>.lc.contains($from.lc) }) with $from;
    my $usable = @ways.first({ .<standing> eq 'native' | 'bridged' });
    return %( |$usable, alternatives => @ways.grep({ .<provider> ne $usable<provider> }).Array ) with $usable;

    my @working = $catalogue.pans(%recipe).grep({ .<standing> eq 'native' | 'bridged' }).map(*<target>);
    stop-with('NO_TARGET_MIX', phrase('change.no-tested-mix-of-works', slug => %recipe<slug>, :$target), :$target, works_in => @working.Array,
        untested => @ways.map(*<provider>).Array);
}

#| Which of the project's own promises this operation must keep, and
#| whether a test protects it.
sub map-promise($project, %intent, %recipe, Str $name, $asked --> Hash) is export {
    my $id = $asked // $project.manifest<operations>{$name}<promise>;
    my @own = own-promises(%intent).map({ %( id => .<id>, summary => .<summary> ) });
    without $id {
        stop-with('PROMISE_REQUIRED', phrase('change.which-of-this-project-promises', slug => %recipe<slug>),
            promises => @own.Array, suggestion => %recipe<promise>, next => { action => 'choose-promise', human_input => ['promise'] });
    }
    my $promise = promise-named(%intent, $id)
        // stop-with('PROMISE_REQUIRED', phrase('change.is-not-one', :$id), promises => @own.Array, suggestion => %recipe<promise>);
    unless $project.tests-naming($id) {
        stop-with(
            'TEST_REQUIRED',
            phrase('change.nothing-tests-yet-write', :$id),
            promise => $id,
            next    => { action => 'write-test', promise => $id },
        );
    }
    %( consumer => $id, consumer_digest => $promise<digest>, publisher => %recipe<promise><id>, publisher_digest => %recipe<promise><digest> );
}

sub selection(%provider, %mix --> Hash) {
    %(
        provider         => %provider<id>,
        title            => %provider<title>,
        package          => %provider<package>,
        version          => %provider<version>,
        language         => %provider<language>,
        adapter          => %provider<adapter>,
        adapter_identity => adapter-identity(%provider<adapter>),
        kind             => %mix<standing>,
        words            => %mix<words>,
        why              => %mix<why>,
        |(artefact => $_ with %provider<artefact>),
    );
}
