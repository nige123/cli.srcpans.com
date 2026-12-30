# Copyright Nige Ltd. Author: Nigel Hamilton.
# What to work on next, as a sum anyone can check.  Every part is counted
# from the catalogue itself; no demand or download figure is guessed at.
use v6.d;

unit module SRCPANS::Discovery::Priority;

#| Categories whose answers depend on nothing outside, so are cheap to check.
my constant SELF-CONTAINED = set <data-formats collections text dates-and-money business testing>;
my constant NEEDS-CARE     = set <security>;

#| { total, parts } for a capability nobody has checked yet.
sub priority-of(%capability, Str $category, @leads, %index --> Hash) is export {
    my $usable = +@leads.grep(*<rights> eq 'permissive');
    my %parts =
        'other recipes are made of it'        => 3 * %index<recipes>.values.grep({ %capability<slug> ∈ .<ingredients> }).elems,
        'its contract is sketched'            => %capability<always>.defined ?? 3 !! 0,
        'packages that may do it'             => min($usable, 4),
        'it can be checked with nothing else' => $category ∈ SELF-CONTAINED ?? 3 !! 0,
        'a mistake in it does harm'           => $category ∈ NEEDS-CARE ?? -2 !! 0,
        'every package found is restricted'   => @leads && !$usable ?? -3 !! 0;
    %( total => %parts.values.sum, parts => %parts.grep(*.value).hash );
}
