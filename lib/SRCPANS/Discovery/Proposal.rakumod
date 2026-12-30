# Copyright Nige Ltd. Author: Nigel Hamilton.
# From a package to what it might be good for: what its author could offer
# as ingredients.  A proposal is somewhere to start.  Nothing is published.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Discovery::Fetch;
use SRCPANS::Discovery::Likeness;
use SRCPANS::Discovery::Source::MetaCPAN;
use SRCPANS::Discovery::Source::PyPI;
use SRCPANS::Discovery::Source::Zef;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Discovery::Proposal;

my constant ENOUGH = 4;            # a person chose this package, so a fainter likeness will do

#| `cpan:Text-CSV_XS` as { package, capabilities }, most alike first.
sub proposal-for(Str $written, @capabilities, SRCPANS::Discovery::Fetch $fetch --> Hash) is export {
    my ($archive, $name) = $written.split(':', 2);
    my $source = source-named($archive, $fetch);
    stop-with('INVALID_ARGUMENT', phrase('discovery.a-package-is-written', archives => 'cpan, pypi, zef')) if not $source or not $name;

    my $lead = $source.package($name) // stop-with('SOURCE_UNAVAILABLE', phrase('discovery.has-no-package-called', source => $archive, :$name));
    my @ways = @capabilities.map({ %( capability => $_, |likeness($_, $lead<id>, $lead<summary>, :chosen) ) });
    my @told = @ways.grep({ .<score> >= ENOUGH or is-already-named($_, $lead) }).sort({ -.<score>, .<capability><slug> });
    %( package => $lead, capabilities => @told.map({ %( |(.<capability><slug title recipe>:p), why => .<why> || phrase('discovery.it-is-listed-there') ) }).Array );
}

sub source-named(Str $archive, $fetch) {
    given $archive {
        when 'cpan' { SRCPANS::Discovery::Source::MetaCPAN.new(:$fetch) }
        when 'pypi' { SRCPANS::Discovery::Source::PyPI.new(:$fetch)     }
        when 'zef'  { SRCPANS::Discovery::Source::Zef.new(:$fetch)      }
        default     { Nil }
    }
}

sub is-already-named(%way, $lead --> Bool) {
    so (%way<capability><leads> // []).first({ .<package>.split('@')[0] eq $lead<package>.split('@')[0] });
}
