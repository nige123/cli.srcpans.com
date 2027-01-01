# Copyright Nige Ltd. Author: Nigel Hamilton.
# A look at what a project depends on: what to keep, what the language or a
# recipe already does, and what this cannot tell.  It reads files on this
# machine.  It runs nothing, asks nobody and changes nothing.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Review::Files;
use SRCPANS::Review::Judge;
use SRCPANS::Review::NPM;
use SRCPANS::Review::Raku;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Review;

#| Worth doing first, then what needs a look, then what stays.
my constant ORDER  = <reuse adopt combine look unknown keep>;
my constant EFFORT = <small medium large>;

sub review-of(IO::Path $folder, $catalogue, %lock, Bool :$may-be-none --> Hash) is export {
    my $files = SRCPANS::Review::Files.new(:$folder);
    my @seen  = (raku-dependencies($folder, $files), npm-dependencies($folder, $files)).grep(*.defined);
    stop-with('INVALID_ARGUMENT', phrase('review.nothing-to-read')) unless @seen or $may-be-none;

    my @findings = @seen.map({ |judged($_, $catalogue, %lock) }).sort({ ORDER.first(.<advice>, :k), EFFORT.first(.<effort>, :k), .<ecosystem>, .<name> });
    %(
        looked-at => @seen.map({ %( ecosystem => .<ecosystem>, manifest => .<manifest>, packages => .<packages>.elems ) }).Array,
        findings  => @findings.Array,
        unknown   => (|@seen.map({ |.<unknown> }), |what-files-left-out($files), phrase('review.reading-only')).Array,
        files     => $files.read,
    );
}

sub judged(%seen, $catalogue, %lock --> List) {
    my @packages = %seen<packages>.map({ %( |$_, ecosystem => %seen<ecosystem> ) });
    my $judge    = SRCPANS::Review::Judge.new(:$catalogue, :%lock, :@packages, node => %seen<node>, loads-by-name => so %seen<unknown>.first(*.contains('worked out as it runs')));
    @packages.map({ $judge.finding($_) }).List;
}

sub what-files-left-out($files --> List) {
    (
        |(phrase('review.stopped-early') if $files.stopped-early),
        |(phrase('review.passed-over', count => $files.passed-over) if $files.passed-over),
    ).List;
}

sub worth-a-look(@findings --> List) is export { @findings.grep({ .<advice> eq any(<reuse adopt combine look>) }).List }
