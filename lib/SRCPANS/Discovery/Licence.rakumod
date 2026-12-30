# Copyright Nige Ltd. Author: Nigel Hamilton.
# INVARIANT respect-authors.srcpans.com lives here in code: what an archive
# says about a licence, read without guessing.  Silence, a vague word and two
# statements that disagree are all unresolved, and wait for a person.
use v6.d;
use SRCPANS::Rights;

unit module SRCPANS::Discovery::Licence;

#| CPAN's own codes, each with one exact meaning, and its SPDX name.
my constant CODES = %(
    'perl_5'       => 'Artistic-1.0-Perl OR GPL-1.0-or-later',
    'mit'          => 'MIT',
    'apache_2_0'   => 'Apache-2.0',
    'artistic_1'   => 'Artistic-1.0-Perl',
    'artistic_2'   => 'Artistic-2.0',
    'bsd'          => 'BSD-3-Clause',
    'freebsd'      => 'BSD-2-Clause',
    'zlib'         => 'Zlib',
    'gpl_1'        => 'GPL-1.0-only',
    'gpl_2'        => 'GPL-2.0-only',
    'gpl_3'        => 'GPL-3.0-only',
    'agpl_3'       => 'AGPL-3.0-only',
    'lgpl_2_1'     => 'LGPL-2.1-only',
    'lgpl_3_0'     => 'LGPL-3.0-only',
    'mozilla_1_1'  => 'MPL-1.1',
);

#| What people write in full, in small letters.  "BSD" alone is not here: there
#| are several, and they ask for different things.
my constant WORDS = %(
    'mit license'                               => 'MIT',
    'the mit license'                           => 'MIT',
    'the mit license (mit)'                     => 'MIT',
    'apache software license'                   => 'Apache-2.0',
    'apache license 2.0'                        => 'Apache-2.0',
    'apache license, version 2.0'               => 'Apache-2.0',
    'apache 2.0'                                => 'Apache-2.0',
    'bsd 3-clause license'                      => 'BSD-3-Clause',
    'bsd-3-clause license'                      => 'BSD-3-Clause',
    'bsd 2-clause license'                      => 'BSD-2-Clause',
    'isc license (iscl)'                        => 'ISC',
    'isc license'                               => 'ISC',
    'python software foundation license'        => 'PSF-2.0',
    'the unlicense (unlicense)'                 => 'Unlicense',
    'zlib/libpng license'                       => 'Zlib',
    'mozilla public license 2.0 (mpl 2.0)'      => 'MPL-2.0',
    'the artistic license 2.0'                  => 'Artistic-2.0',
    'artistic license 2.0'                      => 'Artistic-2.0',
    'https://opensource.org/licenses/artistic-2.0' => 'Artistic-2.0',
    'http://opensource.org/licenses/artistic-2.0'  => 'Artistic-2.0',
    'https://opensource.org/licenses/mit'       => 'MIT',
);

my constant RESTRICTED = / ^ [ A? GPL | LGPL | MPL | EPL | EUPL | CDDL | 'CC-BY-' | SSPL | BUSL ] /;

#| Everything an archive says about one package's licence, as one answer:
#| { licence, class, why }.  The class is permissive, restricted or unresolved.
sub licence-from(*@said --> Hash) is export {
    my @words = @said.grep(*.defined).map(*.Str.trim).grep(*.chars);
    return unresolved('its archive names no licence') unless @words;

    my @read = @words.map(&spdx-for).unique;
    return unresolved("its archive says “{@words[@read.first(Str, :k)].substr(0, 60)}”, which names no one licence") if @read.first(*.defined.not, :k).defined;
    return unresolved("its archive says both {@read.join(' and ')}") if @read > 1;
    read-as(@read[0]);
}

sub spdx-for(Str $said) {
    return CODES{$said}    if CODES{$said}:exists;
    return WORDS{$said.lc} if WORDS{$said.lc}:exists;
    my @names = $said.split(/ \s+ [OR | AND] \s+ | <[()]> /).map(*.trim).grep(*.chars);
    return $said if @names and not @names.first({ not is-spdx($_) });
    Str;
}

sub is-spdx(Str $name --> Bool) { $name ∈ PERMISSIVE or so $name ~~ RESTRICTED }

sub read-as(Str $licence --> Hash) {
    my $class = permissive-choice($licence).defined ?? 'permissive' !! 'restricted';
    my $why   = $class eq 'permissive' ?? 'as its archive states; a person confirms it before adoption' !! 'srcpans takes only permissive licences';
    %( :$licence, :$class, :$why );
}

sub unresolved(Str $why --> Hash) { %( licence => '', class => 'unresolved', :$why ) }
