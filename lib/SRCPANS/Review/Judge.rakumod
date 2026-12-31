# Copyright Nige Ltd. Author: Nigel Hamilton.
# What to do about one dependency, and why.  Keeping it is a good answer, and
# not knowing is an honest one.  Nothing here removes anything.
use v6.d;
use SRCPANS::Catalogue::Standing;
use SRCPANS::Review::Known;
use SRCPANS::Settings;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Review::Judge;

#| Each kind of advice, and where its words are.
constant %ADVICE is export = %(
    adopt   => 'review.advice-adopt',
    combine => 'review.advice-combine',
    keep    => 'review.advice-keep',
    look    => 'review.advice-look',
    reuse   => 'review.advice-reuse',
    unknown => 'review.advice-unknown',
);

has $.catalogue is required;
has %.lock;                              # what the project adopted already
has @.packages is required;              # all of them, to see two of a kind
has $.node;                             # the oldest Node.js the project allows, if it says
has Bool $.loads-by-name = False;        # some code works out what to load as it runs

#| The first of these that applies is the finding.  Reasons to keep come first.
method finding(%package --> Hash) {
    my $answer = self!adopted(%package) // self!left-alone(%package) // self!not-seen(%package)
        // self!recipe-instead(%package) // self!built-in-instead(%package) // self!two-of-a-kind(%package) // earns-its-place(%package);
    %( |%package, |$answer, effort => effort-of(%package) );
}

method !adopted(%package) {
    my $binding = %!lock<bindings>.pairs.first({ name-in(.value<provider><package> // '') eq %package<name> }) // return Nil;
    %( advice => 'keep', why => phrase('review.adopted', name => $binding.key) );
}

method !left-alone(%package) {
    return %( advice => 'keep', why => phrase('review.types-only') ) if %package<name>.starts-with('@types/');
    return Nil unless %package<name> ~~ SENSITIVE;
    %( advice => 'keep', why => phrase('review.sensitive') );
}

#| Not seen is not the same as not used, and says so.
method !not-seen(%package) {
    return Nil if %package<uses>.elems;
    return %( advice => 'keep', why => phrase('review.named-in-settings') ) if %package<named-in>.elems;
    return %( advice => 'unknown', why => phrase('review.loaded-by-name') ) if $!loads-by-name;
    %( advice => 'look', why => phrase('review.not-seen'), verify => phrase('review.verify-not-seen') );
}

#| A recipe that does the same with nothing added, where the catalogue has
#| tested both this package and what the language can do by itself.
method !recipe-instead(%package) {
    return Nil unless %package<ecosystem> eq any(PANS);
    my $language = %package<ecosystem>;
    for $!catalogue.recipes -> %recipe {
        my @ways = $!catalogue.mix(%recipe, $language).&{ ($_, |.<alternatives>) }.grep(*.<provider>.defined);
        next unless @ways.first({ name-in($!catalogue.provider(.<provider>)<package>) eq %package<name> });
        my $own = @ways.first({ .<standing> eq 'native' and $!catalogue.provider(.<provider>)<archive> eq any(COMES-WITH-A-LANGUAGE) });
        next without $own;
        my %way = $!catalogue.provider($own<provider>);
        return %(
            advice => 'reuse',
            recipe => $!catalogue.contract-of(%recipe).selector,
            why    => phrase('review.recipe-does-it', title => %recipe<title>, checks => $own<evidence><passed>),
            mind   => (|(%recipe<gaps> // []), |(%way<limits> // [])).unique.join('; '),
            verify => phrase('review.verify-recipe'),
            page   => "https://srcpans.com/recipes/%recipe<slug>",
            next   => "srcpans show %recipe<slug> --for $language",
        );
    }
    Nil;
}

method !built-in-instead(%package) {
    return Nil unless %package<ecosystem> eq 'npm';
    return toolbox(%package) if %package<name> eq any(TOOLBOXES);
    my $known = %BUILT-IN{%package<name>} // return Nil;
    return Nil if $known<only> and not all(%package<symbols>.list) eq any($known<only>.list);
    %(
        advice => 'adopt',
        why    => phrase('review.node-does-it', instead => $known<instead>, since => $known<since>),
        mind   => $known<mind>,
        here   => self!older-node-allowed($known),
        verify => phrase('review.verify-built-in'),
        page   => $known<page>,
    );
}

#| What is true of this project alone.  It stays out of a copy to share.
method !older-node-allowed($known --> Str) {
    return '' unless $!node.defined and is-older($!node, $known<since>);
    phrase('review.allows-older', node => $!node);
}

sub is-older(Str $one, Str $other --> Bool) {
    my ($mine, $theirs) = ($one, $other).map({ .split('.')».Int.List });
    ($mine[0] <=> $theirs[0] || ($mine[1] // 0) <=> ($theirs[1] // 0)) == Less;
}

#| A toolbox can go only when every part in use has somewhere to go.
sub toolbox(%package) {
    my @parts = %package<symbols>.list;
    return Nil if not @parts or @parts.first({ not %TOOLBOX{$_}:exists });
    %(
        advice => 'adopt',
        why    => phrase('review.toolbox', count => +@parts, parts => @parts.map({ "$_ is %TOOLBOX{$_}" }).join('; ')),
        mind   => phrase('review.toolbox-mind'),
        verify => phrase('review.verify-built-in'),
        page   => 'https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects',
    );
}

method !two-of-a-kind(%package) {
    my $job = %SAME-JOB.pairs.sort(*.key).first({ %package<name> eq any(.value.list) }) // return Nil;
    my @others = @!packages.map(*<name>).grep({ $_ ne %package<name> and $_ eq any($job.value.list) }).sort;
    return Nil unless @others;
    %( advice => 'combine', why => phrase('review.two-of-a-kind', others => @others.join(', '), job => $job.key), verify => phrase('review.verify-combine') );
}

sub earns-its-place(%package --> Hash) {
    my $places = %package<uses>.elems;
    %( advice => 'keep', why => phrase($places == 1 ?? 'review.used-once' !! 'review.used', :$places) );
}

#| How many places would change.  It is a count, not a promise of hours.
sub effort-of(%package --> Str) {
    given %package<uses>.elems {
        when * <= REVIEW-SMALL-JOB  { 'small' }
        when * <= REVIEW-MEDIUM-JOB { 'medium' }
        default                     { 'large' }
    }
}

#| pkg:raku/zef:Tux/Text::CSV@0.022 is Text::CSV; in CPAN's way, Text-CSV is Text::CSV too.
sub name-in(Str $package --> Str) is export {
    my $name = $package.subst(/ '@' <-[@/]>* $ /, '').split('/').tail;
    $package.starts-with('pkg:cpan/') ?? $name.subst('-', '::', :g) !! $name;
}
