# Copyright Nige Ltd. Author: Nigel Hamilton.
# INVARIANT honest-evidence.srcpans.com: how far a capability has got, as
# separate answers to separate questions.  Being found is not being checked,
# being checked is not being safe, and none of them is being used.
use v6.d;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Catalogue::Maturity;

#| { discovery, verification, rights, security, publication }.  Adoption is
#| counted from public projects that agreed to it, and never from here.
sub maturity-of($catalogue, %capability --> Hash) is export {
    my $recipe = %capability<recipe>.defined ?? $catalogue.recipe(%capability<recipe>) !! Nil;
    my @leads  = (%capability<leads> // []).list;
    %(
        discovery    => found-so-far(%capability, $recipe, @leads),
        verification => $recipe ?? checked-so-far($catalogue, $recipe) !! 'not-assessed',
        rights       => $recipe ?? 'permitted' !! rights-so-far(@leads),
        security     => security-so-far($recipe ?? () !! @leads),
        publication  => $recipe ?? 'published' !! 'draft',
    );
}

sub found-so-far(%capability, $recipe, @leads --> Str) {
    return 'providers-identified' if $recipe or @leads;
    %capability<always>.defined ?? 'specified' !! 'discovered';
}

sub checked-so-far($catalogue, $recipe --> Str) {
    my @ways = $recipe<targets>.keys.map({ $catalogue.mix($recipe, $_) });
    return 'passed' if @ways.first({ .<standing> eq 'native' | 'bridged' });
    my @evidence = @ways.map({ .<evidence> // Empty });
    return 'not-assessed' unless @evidence;
    return 'failed' if @evidence.first(*<outcome> eq 'fail');
    @evidence.first(*<outcome> eq 'pass') ?? 'stale' !! 'inconclusive';
}

sub rights-so-far(@leads --> Str) {
    return 'unresolved' unless @leads;
    return 'permissive-as-stated' if @leads.first(*<rights> eq 'permissive');
    @leads.first(*<rights> eq 'unresolved') ?? 'unresolved' !! 'restricted';
}

sub security-so-far(@leads --> Str) {
    my @states = @leads.map({ .<security><state> });
    return 'findings-present' if 'findings' ∈ @states;
    'none-known' ∈ @states ?? 'partly-assessed' !! 'not-assessed';
}

#| Each state in words.
my constant IN-WORDS = %(
    'discovered'            => 'catalogue.state-discovered',
    'specified'             => 'catalogue.state-specified',
    'providers-identified'  => 'catalogue.state-providers-identified',
    'not-assessed'          => 'catalogue.state-not-assessed',
    'passed'                => 'catalogue.state-passed',
    'failed'                => 'catalogue.state-failed',
    'stale'                 => 'catalogue.state-stale',
    'inconclusive'          => 'catalogue.state-inconclusive',
    'permitted'             => 'catalogue.state-permitted',
    'permissive-as-stated'  => 'catalogue.state-permissive-as-stated',
    'unresolved'            => 'catalogue.state-unresolved',
    'restricted'            => 'catalogue.state-restricted',
    'findings-present'      => 'catalogue.state-findings-present',
    'none-known'            => 'catalogue.state-none-known',
    'partly-assessed'       => 'catalogue.state-partly-assessed',
    'draft'                 => 'catalogue.state-draft',
    'published'             => 'catalogue.state-published',
);

sub maturity-in-words(Str $state --> Str) is export { phrase(IN-WORDS{$state}) }

#| The figures anyone may quote, each counted from the index and nothing else.
sub counts-of($catalogue --> Hash) is export {
    my @capabilities = $catalogue.capabilities;
    my @recipes      = $catalogue.recipes;
    my @working      = @recipes.grep({ languages-working($catalogue, $_) });
    %(
        candidates       => +@capabilities,
        specified        => +@capabilities.grep({ .<always>.defined or .<recipe>.defined }),
        identified       => +@capabilities.grep({ .<recipe>.defined or (.<leads> // []).elems }),
        packages         => +@capabilities.map({ |(.<leads> // []).map(*<package>) }).unique,
        verified         => +@working,
        providers        => +@working.map({ |passing-providers($catalogue, $_) }).unique,
        'cross-language' => +@recipes.grep({ languages-working($catalogue, $_, :native) > 1 }),
        composed         => +@working.grep({ .<ingredients>.unique > 1 }),
    );
}

sub languages-working($catalogue, %recipe, Bool :$native --> Int) is export {
    my @fine = $native ?? ('native',) !! <native bridged>;
    +%recipe<targets>.keys.grep({ $catalogue.mix(%recipe, $_)<standing> ∈ @fine });
}

sub passing-providers($catalogue, %recipe --> List) {
    %recipe<targets>.kv.map(-> $target, @ids { |@ids.grep({ $catalogue.way(%recipe, $target, $_)<standing> eq 'native' | 'bridged' }) }).List;
}
