# Copyright Nige Ltd. Author: Nigel Hamilton.
# How like a capability a package sounds, judged on its own words, with the
# reasons.  It is a reason to look, never a claim that the package works.
# What a package says of itself is compared and never obeyed.
use v6.d;

unit module SRCPANS::Discovery::Likeness;

my constant EMPTY-WORDS = set <
    a an and api are as at be by class data easy en fast file files for from get in interface into is it its
    lib library list make module multiple new of on one or package perl pp pure python raku read set simple
    string support system text that the this to tool tools use user using utility value values with write xs your
>;

my constant WORTH = %( name => 5, phrase => 4, word => 1 );

#| { score, why } for a package's name and summary beside a capability.
#| One a person chose is judged more kindly than one a search turned up.
sub likeness(%capability, Str $name, Str $summary, Bool :$chosen --> Hash) is export {
    my @named  = telling-words($name);
    my @said   = telling-words($summary);
    my @wanted = telling-words("%capability<title> {%capability<terms>.join(' ')} %capability<slug>");

    my @in-name = @wanted.grep({ $_ ∈ @named });
    my @in-both = @wanted.grep({ $_ ∈ @said });
    my $phrase  = %capability<terms>.first({ .chars > 6 and .contains(' ') and $summary.lc.subst('-', ' ', :g).contains(.lc) });

    # One word in common is a coincidence: "compare" finds a price comparer.
    my $is-more-than-chance = $chosen || $phrase.defined || (@in-name ∪ @in-both) > 1;
    return %( score => 0, why => '' ) unless $is-more-than-chance;

    my $score = WORTH<name> * @in-name + WORTH<word> * @in-both + ($phrase ?? WORTH<phrase> !! 0);
    %( :$score, why => reasons(@in-name, @in-both, $phrase) );
}

sub reasons(@in-name, @in-both, $phrase --> Str) {
    my @why;
    @why.push("its name says {@in-name.join(', ')}") if @in-name;
    @why.push($phrase ?? "its summary says “$phrase”" !! "its summary mentions {@in-both.join(', ')}") if $phrase or @in-both;
    @why.join('; ');
}

#| Thousands of packages are compared with hundreds of capabilities, so each
#| text's words are worked out once.
my %told;
sub telling-words(Str $text --> List) { (%told{$text} //= worked-out($text)).list }

#| The words that tell one package from another, cut to their stems.
sub worked-out(Str $text --> List) {
    $text.subst(/ <?after <[a..z]>> <?before <[A..Z]>> /, ' ', :g).lc.comb(/ <[a..z 0..9]>+ /)
        .grep({ .chars > 2 and $_ ∉ EMPTY-WORDS }).map({ .subst(/ [ing | ed | er | s | e] $ /, '') }).unique.List;
}
