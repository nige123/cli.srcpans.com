# Copyright Nige Ltd. Author: Nigel Hamilton.
# Perl distributions, from MetaCPAN's public API.
use v6.d;
use SRCPANS::Discovery::Source;
use SRCPANS::Discovery::Likeness;
use SRCPANS::Discovery::Settings;

unit class SRCPANS::Discovery::Source::MetaCPAN does SRCPANS::Discovery::Source;

my constant API    = 'https://fastapi.metacpan.org/v1';
my constant FIELDS = 'distribution,version,license,abstract,author,checksum_sha256,download_url,resources.repository,date';

method name         { 'cpan' }
method language     { 'perl' }
method restrictions { 'open API; ask gently and keep what is answered' }

method package(Str $id) {
    my %document = $.fetch.json('cpan', "{API}/release/$id");
    self!lead-from(%document<read>, %document);
}

method search(%capability --> List) {
    my $words    = %capability<terms>.head(3).map({ '"' ~ $_ ~ '"' }).join(' OR ');
    my $query    = "abstract.analyzed:($words) AND status:latest AND maturity:released";
    my %document = $.fetch.json('cpan', "{API}/release/_search?size=20&_source={FIELDS}&q=" ~ encoded($query));
    my @found    = (%document<read><hits><hits> // []).map(*<_source>);
    @found.map({ self!judged(%capability, $_, %document) }).sort(-*<score>).head(MOST-LEADS).List;
}

method !judged(%capability, %release, %document) {
    my %like = likeness(%capability, %release<distribution>, %release<abstract> // '');
    return Empty if %like<score> < ENOUGH-LIKENESS;
    %( |self!lead-from(%release, %document), score => %like<score>, why => %like<why> );
}

method !lead-from(%release, %document --> Hash) {
    my $id   = %release<distribution>;
    my $repo = %release<resources><repository> // %();
    self.lead(
        %(
            :$id,
            package    => "pkg:cpan/%release<author>/$id\@{%release<version>}",
            summary    => %release<abstract>,
            version    => %release<version>,
            released   => %release<date>,
            publisher  => %release<author>,
            repository => $repo<web> // $repo<url>,
            page       => "https://metacpan.org/dist/$id",
            licences   => said-in(%release<license>),
            artefact   => %( url => %release<download_url>, sha256 => %release<checksum_sha256> ),
        ),
        %document,
    );
}

#| 'unknown' is how CPAN says the author did not.
sub said-in($licences --> List) { ($licences // []).list.grep(none('unknown', 'open_source')).List }

sub encoded(Str $text --> Str) { $text.subst(/ <-[A..Za..z0..9_.~-]> /, { .Str.encode.list.fmt('%%%02X', '') }, :g) }
