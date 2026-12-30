# Copyright Nige Ltd. Author: Nigel Hamilton.
# Finding a recipe from ordinary words, and saying why each one was found.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;

unit module SRCPANS::Catalogue::Search;

my constant SMALL-WORDS = set <a an the to of for in on with without and or my me i we it is like something want do how>;

#| Where a word can match, what it is worth there, and how that is said.
my constant FIELDS = (
    { field => 'slug',     worth => 10, words => 'its name' },
    { field => 'terms',    worth => 6,  words => 'what people call it' },
    { field => 'title',    worth => 5,  words => 'its title' },
    { field => 'problem',  worth => 3,  words => 'the problem it solves' },
    { field => 'promise',  worth => 3,  words => 'its promise' },
    { field => 'examples', worth => 2,  words => 'its example' },
    { field => 'packages', worth => 6,  words => 'a package it can use' },
);

sub search-recipes($catalogue, Str $query, Str :$target, Str :$from, Bool :$all --> List) is export {
    stop-with('INVALID_ARGUMENT', "A search is at most {MAX-QUERY-LENGTH} characters.") if $query.chars > MAX-QUERY-LENGTH;
    my @words = words-in($query);
    my @found = $catalogue.recipes.map({ judged($catalogue, $_, $query, @words, $target) });
    @found   .= grep({ .<score> > 0 }) if @words;
    @found   .= grep({ comes-from($catalogue, .<recipe>, $from) }) with $from;
    @found.sort({ -.<score>, .<recipe><slug> }).List;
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
    my @hits = FIELDS.map(-> %f {
        my $matched = +(@words ∩ words-in(%text{%f<field>}));
        $matched ?? { words => %f<words>, score => %f<worth> * $matched } !! Empty;
    });
    my $phrase = $query.trim.lc;
    @hits.push({ words => 'your exact words', score => 25 }) if $phrase.chars > 3 and %text<terms title problem>.join("\n").lc.contains($phrase);

    my $works = $target.defined && $catalogue.mix(%recipe, $target)<standing> eq 'native' | 'bridged';
    @hits.push({ words => "it works in %LANGUAGE-NAMES{$target}", score => 1 }) if @hits and $works;
    %( :%recipe, score => @hits.map(*<score>).sum, why => @hits.sort(-*<score>).map(*<words>).head(3).Array );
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
