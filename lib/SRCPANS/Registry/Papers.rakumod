# Copyright Nige Ltd. Author: Nigel Hamilton.
# What is written for a private registry: a release somebody could approve,
# and what a project's lock says it uses.  No code of the project's, no path
# and no other dependency is in either.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Registry::Papers;

#| A tested recipe in one language, whole, as a release to put to a person.
sub release-paper($catalogue, %recipe, Str $target --> Hash) is export {
    my %mix = $catalogue.mix(%recipe, $target);
    stop-with('NO_TARGET_MIX', phrase('registry.not-tested-in', slug => %recipe<slug>, :$target)) unless %mix<standing> eq any(<native bridged>);
    my %provider = $catalogue.provider(%mix<provider>);
    %(
        |about-the-recipe($catalogue, %recipe, $target),
        provider     => %( <id version language title package>.map({ $_ => %provider{$_} }) ),
        requires     => %provider<requires>.Array,
        dependencies => %( runtime => what-it-installs(%provider).Array, build => [] ),
        sources      => [%( locator => %provider<source_url>, revision => %provider<version>, relation => relation-to(%provider) ),],
        rights       => %( licence => %provider<rights><licence>, notice => %provider<rights><notice> // '', actions => %provider<rights><actions> ),
        evidence     => evidence-paper(%mix<evidence>),
        files        => %(),
    );
}

#| What every release of a recipe says, whoever made it.
sub about-the-recipe($catalogue, %recipe, Str $target --> Hash) is export {
    my %contract = $catalogue.ingredient(%recipe<ingredient>)<contract>;
    %(
        schema   => 'srcpans.release/1',
        recipe   => %recipe<slug>,
        release  => %recipe<release>,
        title    => %recipe<title>,
        terms    => %recipe<terms>.Array,
        :$target,
        contract => %( id => %contract<id>, version => %contract<version> ),
        promise  => %( <id digest always when protects>.map({ $_ => %recipe<promise>{$_} }) ),
        gaps     => (%recipe<gaps> // []).Array,
    );
}

sub evidence-paper(%evidence --> Hash) {
    %( |<passed failed suite ran_at environment>.map({ $_ => %evidence{$_} }), omitted => (%evidence<omitted> // []).map(*.Str).Array );
}

#| How a provider stands to the software it names: part of a language, written
#| again from it, or the thing itself.
sub relation-to(%provider --> Str) {
    return 'native' if %provider<archive> eq any(COMES-WITH-A-LANGUAGE);
    adds-no-package(%provider) ?? 'translation' !! 'dependency';
}

sub adds-no-package(%provider --> Bool) { so %provider<archive> eq any(ADDS-NO-PACKAGE) }

sub what-it-installs(%provider --> List) {
    return () if adds-no-package(%provider);
    (with-its-version(%provider), |(%provider<dependencies> // []).map(&in-words)).List;
}

sub with-its-version(%provider --> Str) { %provider<package>.contains('@') ?? %provider<package> !! "%provider<package>\@%provider<version>" }
sub in-words($dependency --> Str) { $dependency ~~ Associative ?? ($dependency<package> // canonical($dependency)) !! ~$dependency }

#| Each operation in use, and the two promises it joins.  How they compare is
#| only ever what a person said; unsaid, it is unconfirmed.
sub usage-paper(%lock, %uses, &has-passed, &compared --> Hash) is export {
    %(
        schema      => 'srcpans.usage/1',
        lock_digest => digest-of(%lock),
        uses        => %uses.sort(*.key).map({ use-paper(.key, .value, &has-passed, &compared) }).Array,
    );
}

sub use-paper(Str $name, %binding, &has-passed, &compared --> Hash) {
    my %promise = %binding<promise>;
    %(
        :$name,
        recipe             => %binding<recipe>,
        version            => %binding<release>,
        target             => %binding<target>,
        provider           => %binding<provider><id>,
        provider_version   => %binding<provider><version>,
        promise            => %promise<publisher>,
        promise_digest     => %promise<publisher_digest>,
        own_promise        => %promise<consumer>,
        own_promise_digest => %promise<consumer_digest>,
        relation           => compared($name),
        passed             => so has-passed(%promise<consumer>),
        |(release => $_ with %binding<provider><shared>),
    );
}

#| The registry's release of exactly what a project uses, or nothing.
#| One it took from there is known by its digest, so another of the same
#| version never answers for it.  Of several others, one that may be used is
#| preferred.
sub release-in-use(%binding, @releases) is export {
    my @same = @releases.grep(-> %release { is-the-same(%binding, %release) });
    return @same.first(*<digest> eq $_) with %binding<provider><shared>;
    @same.first(*<standing> eq 'approved') // @same.first(*<standing> eq 'deprecated') // @same.head;
}

#| The same work, language and version of the software, for the same promise.
sub is-the-same(%binding, %release --> Bool) {
    return False unless %release<promise><digest> eq %binding<promise><publisher_digest>;
    return False unless all(<id version>.map({ %release<provider>{$_} eq %binding<provider>{$_} }));
    so all(<recipe release target>.map({ %release{$_} eq %binding{$_} }));
}
