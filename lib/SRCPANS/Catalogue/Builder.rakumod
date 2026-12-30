# Copyright Nige Ltd. Author: Nigel Hamilton.
# Builds the one public index from the reviewed files in catalogue/.  It
# reads and checks; it never runs anything it is given.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Schema;
use SRCPANS::Contract;
use SRCPANS::Catalogue;
use SRCPANS::Catalogue::Standing;
use SRCPANS::Provider::Adapter;
use SRCPANS::Rights;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Catalogue::Builder;

has IO::Path $.source is required;       # a catalogue/ folder
has IO::Path $.schemas is required;      # contracts/v1
has &.read-promise is required;          # an IZ4 file to { id, always, protects, digest, sha256 }

method build(--> Hash) {
    my %ingredients = self!documents('ingredients', 'ingredient');
    my %providers   = self!documents('providers', 'provider', :key<id>);
    my %recipes     = self!recipes;
    check-permissive($_) for %providers.values.sort(*<id>);      # nothing else is published
    check-links(%recipes, %ingredients, %providers);

    my %index = schema => 'srcpans.index/1', :%ingredients, :%providers, :%recipes, evidence => self!evidence(%recipes, %providers);
    %index<revision> = revision-of(%index);
    %index;
}

method !schema(Str $name) { read-json-file($!schemas.add("$name.schema.json")) }

method !documents(Str $folder, Str $schema, Str :$key = 'slug' --> Hash) {
    my %schema = self!schema($schema);
    my %found;
    for $!source.add($folder).dir(test => *.ends-with('.json')).sort -> $file {
        my %document = check-against(%schema, read-json-file($file), what => $file.basename);
        stop-with(
            'INVALID_DOCUMENT',
            phrase('catalogue.is-about-the-names-should', file => $file.basename, named => %document{$key}),
        ) if %document{$key} ne $file.extension('').basename;
        %found{%document{$key}} = %document;
    }
    %found;
}

method !recipes(--> Hash) {
    my %schema = self!schema('recipe');
    $!source.add('recipes').dir(test => none(<. ..>)).grep(*.d).sort.map(-> $folder {
        my %recipe = check-against(%schema, read-json-file($folder.add('recipe.json')), what => $folder.basename);
        stop-with(
            'INVALID_DOCUMENT',
            phrase('catalogue.is-about-the-names-should-match', folder => $folder.basename, slug => %recipe<slug>),
        ) if %recipe<slug> ne $folder.basename;
        my $suite = $folder.add('conformance.json');
        %recipe<promise> = &!read-promise($folder.add('IZ4'));
        %recipe<iz4>     = $folder.add('IZ4').slurp;
        %recipe<cases>   = read-json-file($suite) if $suite.f;
        %recipe<suite>   = digest-of(%recipe<cases> // %recipe<checked_by>);
        %recipe<slug> => %recipe;
    }).hash;
}

#| Evidence is kept only for a recipe and a provider that are here.
method !evidence(%recipes, %providers --> Hash) {
    my %schema = self!schema('evidence');
    my $folder = $!source.add('evidence');
    return {} unless $folder.d;
    $folder.dir(test => *.ends-with('.json')).sort.map(-> $file {
        my %e = check-against(%schema, read-json-file($file), what => $file.basename);
        next unless %recipes{%e<recipe>};
        next unless %providers{%e<provider>};
        evidence-key(%e<recipe>, %e<target>, %e<provider>) => %e;
    }).hash;
}

sub check-links(%recipes, %ingredients, %providers) {
    for %recipes.values -> %recipe {
        check-ingredient($_, %recipe, %ingredients) for %recipe<ingredients>.list;
        check-provider($_, %recipe, %providers)     for %recipe<targets>.values.map(*.Slip);
    }
}

sub check-ingredient(Str $slug, %recipe, %ingredients) {
    return if %ingredients{$slug};
    stop-with('INVALID_DOCUMENT', phrase('catalogue.uses-which', slug => %recipe<slug>, ingredient => $slug));
}

sub check-provider(Str $id, %recipe, %providers) {
    my %provider = %providers{$id} // stop-with('INVALID_DOCUMENT', phrase('catalogue.names-a-provider', slug => %recipe<slug>, :$id));
    stop-with('INVALID_DOCUMENT', phrase('catalogue.uses-an-adapter-for-tests', :$id)) if is-for-tests-only(%provider<adapter>);
}
