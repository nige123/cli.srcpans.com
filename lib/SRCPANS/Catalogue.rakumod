# Copyright Nige Ltd. Author: Nigel Hamilton.
# The public catalogue as one index: what recipes there are, who provides
# them for each language, and what has been checked.  The website, the CLI
# and the JSON API all ask this one class.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Contract;
use SRCPANS::Home;
use SRCPANS::Catalogue::Standing;
use SRCPANS::Catalogue::Search;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Catalogue;

#| Which way to cook a recipe is offered first.
my constant RANK = %( native => 0, bridged => 1, 'needs-recheck' => 2, none => 3 );

has %.index is required;
has DateTime $.now = DateTime.now(:0timezone);

#| Read an index: the one named, the one refreshed onto this machine, or
#| the one srcpans was released with.
method load(IO() :$from, *%rest) {
    my $file = $from // self!kept-index // %?RESOURCES<index.json>.IO;
    my %index = read-json-file($file);
    self.from-index(%index, |%rest);
}

method from-index(%index, *%rest) {
    unless (%index<schema> // '') eq 'srcpans.index/1' {
        stop-with('UNSUPPORTED_CONTRACT', phrase('catalogue.this-srcpans-cannot-read', schema => (%index<schema> // 'nothing')));
    }
    unless %index<revision> eq revision-of(%index) {
        stop-with('INVALID_DOCUMENT', phrase('catalogue.the-index-does-not-match'));
    }
    self.new(:%index, |%rest);
}

method !kept-index() {
    my $file = srcpans-home.add('index/index.json');
    $file.f ?? $file !! Nil;
}

sub revision-of(%index --> Str) is export {
    digest-of(%index.grep({ .key ne 'revision' }).hash).substr(0, 16);
}

method revision(--> Str) { %!index<revision> }

method recipes(--> List)     { %!index<recipes>.values.sort(*<slug>).List }
method ingredients(--> List) { %!index<ingredients>.values.sort(*<slug>).List }
#| What software needs to do, whether or not there is a tested way.  An
#| index made before these were kept has none.
method capabilities(--> List)  { (%!index<capabilities> // {}).values.sort(*<slug>).List }
method capability(Str $slug)   { (%!index<capabilities> // {}){$slug} }
method categories(--> List)    { (%!index<categories> // []).List }

method provider(Str $id)     { %!index<providers>{$id} }
method ingredient(Str $slug) { %!index<ingredients>{$slug} }

#| A recipe by its slug, or by a selector such as batch-orders@1.
method recipe(Str $selector) {
    my ($slug, $major) = $selector.split('@', 2);
    my $recipe = %!index<recipes>{$slug};
    return Nil without $recipe;
    return Nil if $major.defined and $major ne any($recipe<release>, $recipe<release>.split('.')[0]);
    $recipe;
}

method wanted-recipe(Str $selector) {
    self.recipe($selector)
        // stop-with('UNKNOWN_RECIPE', phrase('catalogue.there-is-no-recipe-called', :$selector), recipe => $selector);
}

method contract-of(%recipe --> SRCPANS::Contract) {
    SRCPANS::Contract.from-record(self.ingredient(%recipe<ingredient>)<contract>);
}

#| How a recipe stands in one language: the provider chosen, why, and what
#| has been checked.
method mix(%recipe, Str $target --> Hash) {
    my @ways = (%recipe<targets>{$target} // []).map({ self.way(%recipe, $target, $_) });
    my $best = @ways.sort({ RANK{.<standing>} // 9 }).head;
    return %( :$target, standing => 'none', words => 'No mix yet', alternatives => [] ) without $best;
    %( |$best, :$target, alternatives => @ways.grep({ .<provider> ne $best<provider> }).Array );
}

method way(%recipe, $target, $provider-id --> Hash) {
    my %provider = self.provider($provider-id);
    my %evidence = %!index<evidence>{evidence-key(%recipe<slug>, $target, $provider-id)} // {};
    my $standing = standing-of(%recipe, %provider, $target, %evidence, $!now);
    %(
        provider => $provider-id,
        :$standing,
        words    => standing-in-words($standing, %provider<language>),
        why      => reason-for($standing, %evidence, $!now),
        evidence => %evidence || Nil,
    );
}

#| The way this provider cooks it, in the first language where it now works.
method working-way(%recipe, Str $provider --> Hash) {
    my @ways = %recipe<targets>.kv.map(-> $target, @ids { $provider eq any(@ids) ?? self.way(%recipe, $target, $provider) !! Empty });
    @ways.first({ .<standing> eq 'native' | 'bridged' }) // {};
}

method pans(%recipe --> List) { PANS.map({ self.mix(%recipe, $_) }).List }

method find(Str $query, Str :$target, Str :$from, Bool :$all --> List) {
    search-recipes(self, $query, :$target, :$from, :$all);
}

#| Capabilities nobody has checked a way to do yet: worth knowing of, and
#| never mixed in with those that work.
method find-untested(Str $query --> List) { search-capabilities(self, $query) }

#| Ingredients by how many public recipes each supports.
method busiest-ingredients(--> List) {
    self.recipes.map(*<ingredients>.list.unique.Slip).Bag.sort({ -.value, .key })
        .map({ %( ingredient => .key, recipes => .value ) }).List;
}

#| For one language: each ingredient that alone stands between recipes and
#| a working mix.  An opportunity, never a promise that it will work.
method opportunities(Str $target --> List) {
    my @blocked-by-one = self.recipes.map(-> %recipe {
        my @missing = %recipe<ingredients>.grep({ not self!has-provider($_, $target) });
        @missing == 1 ?? @missing[0] !! Empty;
    });
    @blocked-by-one.Bag.sort({ -.value, .key }).map({ %( ingredient => .key, unlocks => .value ) }).List;
}

method !has-provider(Str $slug, Str $target --> Bool) {
    so self.recipes.grep(*<ingredient> eq $slug).first({ self.mix($_, $target)<standing> eq 'native' | 'bridged' });
}
