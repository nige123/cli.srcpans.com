# Copyright Nige Ltd. Author: Nigel Hamilton.
# INVARIANT respect-authors.srcpans.com lives here in code.
# Who made the code of a recipe, people and machines, and whose it is.  A
# translation does not make it ours.  What nobody has settled is listed, and
# while anything is on that list the recipe is not given out as a release.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Provider::Shipped;
use SRCPANS::Rights;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Kit::Authorship;

#| The code srcpans carries for this, or nothing when it is a package's.
sub our-code-in(%provider) is export { shipped-operation(%provider<adapter>) }

sub code-digest(%operation --> Str) is export { digest-of(sources-of(%operation)) }

#| What is written down of who made it: its own record, or the one for all
#| the code that was written here and made from nobody else's.
sub authorship-of($catalogue, %provider --> Hash) is export {
    my %known = $catalogue.index<authorship> // {};
    return %known<made>{%provider<id>}.hash if %known<made>{%provider<id>};
    return {} if is-made-from-another(%provider);
    (%known<made><native> // {}).hash;
}

#| Code that carries somebody else's notice is theirs too, whatever the
#| records forgot to say.
sub is-made-from-another(%provider --> Bool) is export {
    my $operation = our-code-in(%provider) // return False;
    so sources-of($operation).values.first(/ ^^ ['#' | '//'] ' Made from ' /);
}

#| The review of exactly this code, or nothing: one of other code says
#| nothing about it.
sub review-of($catalogue, %provider --> Hash) is export {
    my $operation = our-code-in(%provider) // return {};
    my %review    = ($catalogue.index<authorship><reviews> // {}){%provider<adapter>} // {};
    return {} unless (%review<code_sha256> // '') eq code-digest($operation);
    %review;
}

#| The licence its code goes out under.  Work made from somebody's keeps
#| theirs; what was written here is Apache-2.0.
sub licence-of-code(%provider, %authorship --> Str) is export {
    (%authorship<relation> // '') eq 'native' ?? 'Apache-2.0' !! %provider<rights><licence>;
}

#| Everything a person still has to settle, in words.  Empty is ready.
sub left-to-settle($catalogue, %recipe, %provider, Str $target --> List) is export {
    my %made = authorship-of($catalogue, %provider);
    return (phrase('kit.no-record'),) unless %made;
    my $evidence = $catalogue.way(%recipe, $target, %provider<id>);
    (
        |(phrase('kit.licence-unsettled') unless permissive-choice(licence-of-code(%provider, %made)).defined and may-pass-on(%provider)),
        |(phrase('kit.owner-unsettled', why => %made<copyright><why>) if %made<copyright><standing> ne 'resolved'),
        |(phrase('kit.makers-unsaid') unless %made<contributions><people> and %made<contributions><machines>.defined),
        |(phrase('kit.not-read') unless (review-of($catalogue, %provider)<outcome> // '') eq 'passed'),
        |(phrase('kit.not-passing', why => $evidence<words>) if $evidence<standing> ne 'native'),
    ).List;
}

sub may-pass-on(%provider --> Bool) {
    not <adapt redistribute>.first({ (%provider<rights><actions>{$_} // '') ne 'allowed' }).defined;
}
