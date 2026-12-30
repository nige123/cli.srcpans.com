# Copyright Nige Ltd. Author: Nigel Hamilton.
# A recipe as data, the same for the command, the JSON API and Agent view.
use v6.d;

use SRCPANS::Catalogue::Maturity;

unit module SRCPANS::Catalogue::Records;

#| A recipe a search found, why, and how it stands in each language asked of.
sub found-record($catalogue, %found, Str :$language --> Hash) is export {
    my %recipe = %found<recipe>;
    my @pans   = $language ?? ($catalogue.mix(%recipe, $language),) !! $catalogue.pans(%recipe);
    %(
        recipe  => $catalogue.contract-of(%recipe).selector,
        slug    => %recipe<slug>,
        title   => %recipe<title>,
        problem => %recipe<problem>,
        why     => %found<why>,
        pans    => @pans.map({ %( target => .<target>, standing => .<standing>, words => .<words>, provider => .<provider> // Nil ) }).Array,
    );
}

#| A capability, how far it has got, and the packages that may do it.
sub capability-record($catalogue, %capability --> Hash) is export {
    %(
        |(%capability<slug title does terms category takes gives always recipe reference>:p),
        maturity => maturity-of($catalogue, %capability),
        leads    => (%capability<leads> // []).Array,
        revision => $catalogue.revision,
    );
}

#| Everything public about one recipe, in one language or in all of them.
sub recipe-record($catalogue, %recipe, Str :$language --> Hash) is export {
    my @mixes = $language ?? ($catalogue.mix(%recipe, $language),) !! $catalogue.pans(%recipe);
    %(
        recipe   => $catalogue.contract-of(%recipe).selector,
        |(%recipe<slug release title problem example promise gaps credits ingredients>:p),
        contract => $catalogue.ingredient(%recipe<ingredient>)<contract>,
        pans     => @mixes.map({ with-its-provider($catalogue, %recipe, $_) }).Array,
        revision => $catalogue.revision,
    );
}

sub with-its-provider($catalogue, %recipe, %mix --> Hash) {
    my $provider = %mix<provider> ?? $catalogue.provider(%mix<provider>) !! Nil;
    %( |%mix, code => %recipe<code>{%mix<target>} // Nil, |(provider_record => $_ with $provider) );
}
