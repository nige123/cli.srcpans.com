# Copyright Nige Ltd. Author: Nigel Hamilton.
# Python packages, from PyPI's JSON API.  PyPI has no search for programs,
# so a package is looked up by the name somebody suggested.
use v6.d;
use SRCPANS::Discovery::Source;

unit class SRCPANS::Discovery::Source::PyPI does SRCPANS::Discovery::Source;

method name         { 'pypi' }
method language     { 'python' }
method restrictions { 'JSON API open to all; ask gently and keep what is answered' }

method package(Str $id) {
    my %document = $.fetch.json('pypi', "https://pypi.org/pypi/$id/json");
    my %info     = %document<read><info>;
    my $file     = (%document<read><urls> // []).list.sort({ .<packagetype> eq 'sdist' ?? 0 !! 1 }).head;
    self.lead(
        %(
            id         => %info<name>,
            package    => "pkg:pypi/{%info<name>.lc.subst(/<[_.]>/, '-', :g)}\@{%info<version>}",
            summary    => %info<summary>,
            version    => %info<version>,
            released   => $file<upload_time>,
            publisher  => %info<author> || %info<maintainer> || (%info<author_email> // '').split('<')[0],
            repository => source-link(%info),
            page       => "https://pypi.org/project/%info<name>/",
            licences   => licences-said(%info),
            artefact   => ($file ?? %( url => $file<url>, sha256 => $file<digests><sha256> ) !! %()),
            security   => flaws-in(%document<read>, %document<retrieved_at>),
        ),
        %document,
    );
}

sub source-link(%info --> Str) {
    my %links = %info<project_urls> // %();
    my @hosts = %links.sort(*.key).map(*.value).grep(/ 'github.com' | 'gitlab.com' | 'codeberg.org' /);
    @hosts.map({ .match(/ 'https://' <-[/]>+ '/' <-[/#?]>+ '/' <-[/#?]>+ /) // Empty })».Str.first // '';
}

#| An SPDX expression is the publisher's exact word.  Before those existed
#| there was a list to choose from, and before that a line of free text.
sub licences-said(%info --> List) {
    return (%info<license_expression>,) if %info<license_expression>;
    my @chosen = (%info<classifiers> // []).grep(*.starts-with('License :: ')).map(*.split(' :: ').tail).grep(none('OSI Approved', 'BSD License'));
    return @chosen.List if @chosen;
    my $line = (%info<license> // '').lines[0] // '';
    ($line,);
}

#| PyPI reports the flaws the Python Packaging Authority knows of.
sub flaws-in(%read, Str $at --> Hash) {
    without %read<vulnerabilities> { return %( state => 'not-assessed', why => 'PyPI did not say' ) }
    my @known = %read<vulnerabilities>.grep({ not .<withdrawn> }).map(*<id>);
    %( state => (@known ?? 'findings' !! 'none-known'), by => 'the advisories PyPI lists', :$at, known => @known.Array );
}
