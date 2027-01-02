# Copyright Nige Ltd. Author: Nigel Hamilton.
# Builds the one public index from the reviewed files in catalogue/.  It
# reads and checks; it never runs anything it is given.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Schema;
use SRCPANS::Contract;
use SRCPANS::Catalogue;
use SRCPANS::Catalogue::Capabilities;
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
    take-out-withdrawn(withdrawn-in($!source), %recipes, %providers);
    check-permissive($_) for %providers.values.sort(*<id>);      # nothing else is published
    check-links(%recipes, %ingredients, %providers);

    my %index = schema => 'srcpans.index/1', :%ingredients, :%providers, :%recipes, evidence => self!evidence(%recipes, %providers),
        categories => self!categories, capabilities => self!capabilities(%recipes), adapters => identities-of(%providers), authorship => self!authorship(%providers);
    %index<revision> = revision-of(%index);
    %index;
}

#| What each adapter is exactly, for a reader that cannot work it out from
#| this code: a check made with another one says nothing about it.
sub identities-of(%providers --> Hash) {
    %providers.values.map(*<adapter>).unique.map({ $_ => adapter-identity($_) }).hash;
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
    my %schema   = self!schema('recipe');
    my @folders  = $!source.add('recipes').dir(test => none(<. ..>)).grep(*.d).sort;
    my %promises = @folders.hyper(:batch(1), :degree(6)).map({ .basename => &!read-promise(.add('IZ4')) });
    @folders.map(-> $folder {
        my %recipe = check-against(%schema, read-json-file($folder.add('recipe.json')), what => $folder.basename);
        stop-with(
            'INVALID_DOCUMENT',
            phrase('catalogue.is-about-the-names-should-match', folder => $folder.basename, slug => %recipe<slug>),
        ) if %recipe<slug> ne $folder.basename;
        my $suite = $folder.add('conformance.json');
        %recipe<promise> = %promises{$folder.basename};
        %recipe<cases>   = read-json-file($suite) if $suite.f;
        %recipe<suite>   = digest-of(%recipe<cases> // %recipe<checked_by>);
        %recipe<slug> => %recipe;
    }).hash;
}

method !categories(--> Array) { categories-in($!source).map({ %( name => .<category>, title => .<title> ) }).Array }

#| Each capability with the packages found for it.  One that names a recipe
#| which is not here, because it was withdrawn, is a candidate again.
method !capabilities(%recipes --> Hash) {
    my %leads     = leads-in($!source);
    my @withdrawn = withdrawn-in($!source);
    capabilities-in($!source).map(-> %capability {
        my %found = %leads{%capability<slug>} // %();
        my @leads = (%found<leads> // []).grep({ not is-withdrawn(@withdrawn, .<package>) });
        my %known = %capability;
        %known<recipe>:delete unless %recipes{%capability<recipe> // ''};
        %capability<slug> => %( |%known, leads => @leads.Array, |(reference => $_ with %found<reference>) );
    }).hash;
}

#| Who made the code carried here, and who read it.  A record about something
#| that is not in this index is left out.
method !authorship(%providers --> Hash) {
    my %made    = self!documents('authorship', 'authorship', :key<made>);
    my %reviews = self!documents('reviews', 'code-review', :key<adapter>);
    my $adapters = %providers.values.map(*<adapter>).Set;
    %(
        made    => %made.grep({ .key eq 'native' or %providers{.key} }).hash,
        reviews => %reviews.grep({ .key ∈ $adapters }).hash,
    );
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

#| What a maintainer withdrew is in no public index, and nothing here points
#| to it.
sub take-out-withdrawn(@withdrawn, %recipes, %providers) {
    %recipes{$_}:delete   for %recipes.keys.grep({ is-withdrawn(@withdrawn, $_) });
    %providers{$_}:delete for %providers.keys.grep({ is-withdrawn(@withdrawn, $_) or is-withdrawn(@withdrawn, %providers{$_}<package>) });
    for %recipes.values -> %recipe {
        %recipe<targets> = %recipe<targets>.map({ .key => .value.grep({ %providers{$_} }).Array }).grep(*.value.elems).hash;
    }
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
