# Copyright Nige Ltd. Author: Nigel Hamilton.
# INVARIANT respect-authors.srcpans.com lives here in code.
# Which licence a LICENSE file is, read word for word.  A standard text with a
# clause added, taken out or changed is another licence, and a person reads it.
use v6.d;
use SRCPANS::Document;

unit module SRCPANS::Port::Wording;

#| Where each standard text begins and ends, in small letters without marks,
#| and the digests of what is between.  Most licences have one; the ISC has a
#| few that differ only in whose liability they name.
my constant @TEXTS = (
    { from => 'permission is hereby granted free of charge', to => 'dealings in the software', known => {
        '0cf21bdfd1964a97a8615e128534845826afbc887edc95aa5c925cbf64386b5c' => 'MIT',
    } },
    { from => 'permission to use copy modify', to => 'performance of this software', known => {
        '217da0747cec63a2e734185db11cbaa819bcd9e5b83cd12f812128fffe66e26a' => 'ISC',
        '280d76b420aeff51730e96577a2466120c91213f03dd50d60107078c498c5b29' => 'ISC',
        '88b7717fcdd81146db5806f169a2882599b1b6575d65b88971edaa913b7dbfa4' => 'ISC',
        '25a274d52b3014d9bd64e0f3362fd279ac1655f163d5c518f6b9f6c43354802c' => '0BSD',
    } },
    { from => 'redistribution and use in source', to => 'possibility of such damage', known => {
        '7b43bef72b707846c62d729384ae733ac76105d71b266bb2a8e94aa243994961' => 'BSD-3-Clause',
        'af5280fe5290abff6c81496b2430fa3ae4506a40df2cd4b45e8d5729e5615ac1' => 'BSD-2-Clause',
    } },
    { from => 'apache license version 2 0 january 2004', to => 'end of terms and conditions', known => {
        'f45538b138cf9aea39fa205de037a0bede8305e68281650e7ab809a8b3ebb2f0' => 'Apache-2.0',
        '296a35b4f3b6a7e90a68c08362fc50009807cd0dfd4f78f36f4062bd4d202555' => 'Apache-2.0',
    } },
    { from => 'this is free and unencumbered', to => 'for more information please refer to', known => {
        'a8df8a1c875157a4af249f570e7fc8ab92a1cad85ea4dc195972bc3d7665aa53' => 'Unlicense',
    } },
    { from => 'this software is provided as is without any express', to => 'from any source distribution', known => {
        '1b8c5cd52eceb19ab0bc3cb40be110b1c0e7fa2671a3fe5866e59dd1502e69c7' => 'Zlib',
    } },
);

#| What may stand around a standard text and change nothing: its own name, and
#| Apache's advice on how to apply it.
my constant TITLES = set <the a mit isc bsd 0bsd apache zlib license licence licenses 2 3 clause simplified new or revised unlicense http https www unlicense org opensource com this software is released under>;
my constant HOW-TO-APPLY = 'appendix how to apply the apache license to your work';

#| Its SPDX name, or nothing when it is not word for word one of these.
sub licence-worded(Str $text --> Str) is export {
    my $words = without-marks($text);
    for @TEXTS -> %text {
        my @at = $words.indices(%text<from>);
        next unless @at;
        return Str if @at > 1;                          # two licences in one file is a question
        return named-by($text, $words, @at[0], %text);
    }
    Str;
}

sub named-by(Str $text, Str $words, Int $from, %text --> Str) {
    my $ends = $words.rindex(%text<to>) // return Str;
    my $to   = $ends + %text<to>.chars;
    my $name = %text<known>{digest-of-text(one-holder($words.substr($from, $to - $from)))} // return Str;
    return $name if adds-nothing($text, $words.substr($to).trim);
    Str;
}

#| Nothing is left once the names, the dates and the licence's own title go.
sub adds-nothing(Str $text, Str $after --> Bool) {
    return True if $after.starts-with(HOW-TO-APPLY) and not $after.contains('commons clause');
    my $opening = $text.lc.match(/ 'permission ' | 'redistribution ' | 'apache license' | 'this is free and' | 'this software is provided' /);
    my $before  = $opening ?? $text.substr(0, $opening.from) !! '';
    my @around  = |$before.lines.grep({ not says-whose($_) }), $after;
    so without-marks(@around.join(' ')).words.all ∈ TITLES;
}

#| A line that says whose the work is.
sub says-whose(Str $line --> Bool) is export { so $line ~~ / ^ \W* [:i 'copyright' | '(c)' | '©' | 'all rights reserved'] / }

sub without-marks(Str $text --> Str) { $text.lc.comb(/ <[a..z 0..9]>+ /).join(' ') }

#| The BSD texts name their holder inside, and number their points or not.
sub one-holder(Str $words --> Str) {
    return $words unless $words.starts-with('redistribution');
    $words.subst(/ 'neither the name' s? ' ' . **? 1..90 ' may be used' /,     'neither the name of the holder may be used')
          .subst(/ 'provided by ' . **? 1..80 ' as is and' /,                 'provided by the holder as is and')
          .subst(/ 'in no event shall ' . **? 1..80 ' be liable' /,           'in no event shall the holder be liable')
          .subst(/ ' ' <[1..4]> <?before ' '> /, '', :g);
}
