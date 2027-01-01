# Copyright Nige Ltd. Author: Nigel Hamilton.
# Finding a recipe from ordinary words, and saying why each one was found.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Catalogue::Search;

my constant SMALL-WORDS = set <a an the to of for in on with without and or my me i we it is like something want do how make get use up out from>;

#| What is done, and not to what. "Parse an email" is about email: a recipe
#| that only parses is no answer to it.
my constant ACTION-WORDS = <parse read write load save open create generate build convert turn change check validate verify find add remove delete send run show calculate compute handle process extract>;

#| Where a word can match, what it is worth there, and how that is said.
my constant FIELDS = (
    { field => 'slug',     worth => 10, words => 'catalogue.its-name' },
    { field => 'terms',    worth => 6,  words => 'catalogue.what-people-call-it' },
    { field => 'title',    worth => 5,  words => 'catalogue.its-title' },
    { field => 'problem',  worth => 3,  words => 'catalogue.the-problem-it-solves' },
    { field => 'promise',  worth => 3,  words => 'catalogue.its-promise' },
    { field => 'examples', worth => 2,  words => 'catalogue.its-example' },
    { field => 'packages', worth => 6,  words => 'catalogue.a-package-it-can-use' },
);

sub search-recipes($catalogue, Str $query, Str :$target, Str :$from, Bool :$all --> List) is export {
    stop-with('INVALID_ARGUMENT', phrase('catalogue.a-search-is-at-most', most => MAX-QUERY-LENGTH)) if $query.chars > MAX-QUERY-LENGTH;
    my @words = words-in($query);
    my @found = $catalogue.recipes.map({ judged($catalogue, $_, $query, @words, $target) });
    @found   .= grep({ .<score> > 0 }) if @words;
    @found   .= grep({ comes-from($catalogue, .<recipe>, $from) }) with $from;
    @found.sort({ -.<score>, .<recipe><slug> }).List;
}

sub search-capabilities($catalogue, Str $query --> List) is export {
    my @words = words-in($query);
    my @found = $catalogue.capabilities.grep({ not .<recipe>.defined }).map(-> %c {
        my $name  = +(@words ∩ words-in("{%c<title>} {%c<terms>.join(' ')}"));
        my $does  = +(@words ∩ words-in(%c<does>));
        my $exact = $query.trim.chars > 3 && "{%c<title>}\n{%c<terms>.join("\n")}".lc.contains($query.trim.lc);
        %( capability => %c, score => 5 * $name + 2 * $does + ($exact ?? 25 !! 0) );
    });
    @found.grep({ .<score> > 4 and is-about(@words, words-in("{.<capability><title>} {.<capability><terms>.join(' ')} {.<capability><does>}")) }).sort({ -.<score>, .<capability><slug> }).List;
}

sub words-in(Str $text --> List) {
    $text.lc.comb(/ <[\w]>+ /).grep({ $_ ∉ SMALL-WORDS }).map(&stem).unique.List;
}

#| "parsing", "parses" and "parse" should all find a parser.
sub stem(Str $word --> Str) {
    return $word if $word.chars < 5;
    $word.subst(/ [ ing | es | s | ed | e ] $ /, '');
}

sub judged($catalogue, %recipe, Str $query, @words, $target --> Hash) {
    my %text = searchable-text($catalogue, %recipe);
    return %( :%recipe, score => 0, why => [] ) unless is-about(@words, words-in(%text.values.join("\n")));

    my @hits = FIELDS.map(-> %f {
        my $matched = +(@words ∩ words-in(%text{%f<field>}));
        $matched ?? { words => phrase(%f<words>), score => %f<worth> * $matched } !! Empty;
    });
    my $exactly = $query.trim.lc;
    @hits.push({ words => phrase('catalogue.your-exact-words'), score => 25 }) if $exactly.chars > 3 and %text<terms title problem>.join("\n").lc.contains($exactly);

    my $works = $target.defined && $catalogue.mix(%recipe, $target)<standing> eq 'native' | 'bridged';
    @hits.push({ words => phrase('catalogue.it-works-in', language => %LANGUAGE-NAMES{$target}), score => 1 }) if @hits and $works;
    %( :%recipe, score => @hits.map(*<score>).sum, why => @hits.sort(-*<score>).map(*<words>).head(3).Array );
}

#| Whether a text has something the question is about. A question of nothing
#| but actions is about those.
sub is-about(@words, @text --> Bool) {
    state $actions = ACTION-WORDS.map(&stem).Set;
    my @things = @words.grep({ $_ ∉ $actions });
    not @things or so @things ∩ @text;
}

sub searchable-text($catalogue, %recipe --> Hash) {
    my @providers = %recipe<targets>.values.map(*.Slip).unique.map({ $catalogue.provider($_) });
    %(
        slug     => %recipe<slug>,
        title    => %recipe<title>,
        problem  => %recipe<problem>,
        terms    => %recipe<terms>.join("\n"),
        promise  => %recipe<promise><always>,
        examples => %recipe<example><words>,
        packages => @providers.map({ "{.<package>} {.<title>}" }).join("\n"),
    );
}

#| `cpan:Minion` keeps recipes with a provider from that archive and name.
sub comes-from($catalogue, %recipe, Str $origin --> Bool) {
    so %recipe<targets>.values.map(*.Slip).first({ $catalogue.provider($_)<package>.lc.contains($origin.lc) });
}

#| A word in the description and nowhere else: a lead may be nearer.
sub is-only-faint(%found --> Bool) is export { %found<why>.join eq phrase('catalogue.the-problem-it-solves') }

#| A task nobody has tested, and yet more of what was asked for.  "Send an
#| email" is not answered by a recipe that reads one.
sub is-nearer(%task, %found, Str $query --> Bool) is export {
    my @words = words-in($query);
    share-of(@words, %task) > share-of(@words, %found<recipe>);
}

#| How many of the words are in its name, its title or what people call it.
sub share-of(@words, %it --> Int) { +(@words ∩ words-in("{%it<slug>} {%it<title>} {%it<terms>.join(' ')}")) }
