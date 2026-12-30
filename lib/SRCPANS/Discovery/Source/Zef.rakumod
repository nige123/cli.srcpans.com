# Copyright Nige Ltd. Author: Nigel Hamilton.
# Raku distributions, from zef's own index.  It is one document, so every
# question after the first is answered on this machine.
use v6.d;
use SRCPANS::Discovery::Source;
use SRCPANS::Discovery::Likeness;
use SRCPANS::Discovery::Settings;

unit class SRCPANS::Discovery::Source::Zef does SRCPANS::Discovery::Source;

has $!document;
has %!newest;             # name => its newest release from each publisher

method name         { 'zef' }
method language     { 'raku' }
method restrictions { 'one public index, fetched whole' }

method !index() {
    return with $!document;
    $!document = $.fetch.json('zef', 'https://360.zef.pm/index.json');
    for $!document<read>.list -> %release {
        my $kept = %!newest{%release<name>}{%release<auth>};
        next if $kept and Version.new(version-of($kept)) after Version.new(version-of(%release));
        %!newest{%release<name>}{%release<auth>} = %release;
    }
    $!document<read>:delete;
}

sub version-of(%release --> Str) { (%release<version> // %release<ver> // '0').Str }

#| Several people may publish the same name.  The one released most often is
#| usually the one kept up; the lead names its publisher, so it can be seen.
method package(Str $id) {
    self!index;
    my $releases = %!newest{$id} // return Nil;
    my $release  = $releases.values.sort({ Version.new(version-of($_)) }).tail;
    %( |self!lead-from($release), |(others => $releases.keys.grep(* ne $release<auth>).sort.Array if $releases.elems > 1) );
}

method search(%capability --> List) {
    self!index;
    my @judged = %!newest.keys.sort.map(-> $name {
        my %release = %!newest{$name}.values.sort({ Version.new(version-of($_)) }).tail;
        my %like    = likeness(%capability, $name, (%release<description> // '').Str);
        %like<score> >= ENOUGH-LIKENESS ?? %( :%release, |%like ) !! Empty;
    });
    @judged.sort({ -.<score>, .<release><name> }).head(MOST-LEADS).map({ %( |self!lead-from(.<release>), score => .<score>, why => .<why> ) }).List;
}

method !lead-from(%release --> Hash) {
    my $id = %release<name>;
    self.lead(
        %(
            :$id,
            package    => "pkg:raku/%release<auth>/$id\@{version-of(%release)}",
            summary    => %release<description>,
            version    => version-of(%release),
            publisher  => (%release<authors> // %release<author> // %release<auth>).list.join(', '),
            repository => (%release<source-url> // %release<support><source> // '').Str,
            page       => "https://raku.land/%release<auth>/$id",
            licences   => (%release<license>,),
            artefact   => %( url => "https://360.zef.pm/{%release<path> // ''}" ),
        ),
        $!document,
    );
}
