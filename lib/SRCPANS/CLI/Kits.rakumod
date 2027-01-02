# Copyright Nige Ltd. Author: Nigel Hamilton.
# The commands that give a recipe out as a folder of its own, and say
# whether a folder somebody has is still the release that was signed.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Failure;
use SRCPANS::Kit::Authorship;
use SRCPANS::Kit::Folder;
use SRCPANS::Proof::Book;
use SRCPANS::Proof::Pack;
use SRCPANS::Settings;
use SRCPANS::Signing::Trust;
use SRCPANS::Words::Dictionary;

unit role SRCPANS::CLI::Kits;

sub outcome(Str $code, Str $message, Bool :$ok = True, *%more --> Hash) {
    %( schema => 'srcpans.result/1', :$ok, :$code, :$message, project_changed => False, |%more );
}

#| The folder, unsigned.  What is not settled stops it, unless a draft is
#| what was asked for.
method write-a-kit() {
    my $catalogue = self.catalogue;
    my %recipe    = $catalogue.wanted-recipe(self.asked.words[1] // stop-with('INVALID_ARGUMENT', phrase('proof.which-recipe')));
    my $target    = self.language(self.asked.flag('for') // 'raku');
    my $into      = self.asked.needed-flag('into').IO;
    stop-with('INVALID_ARGUMENT', phrase('actions.is-already-there-choose', :$into)) if $into.e;

    my @left  = left-to-settle($catalogue, %recipe, own-way($catalogue, %recipe, $target), $target);
    stop-if-unsettled(%recipe, $target, @left) unless self.asked.flag('draft');
    my %files = kit-for($catalogue, %recipe, $target);
    write-whole($into.add(.key), .value) for %files;
    outcome('KIT_WRITTEN', phrase(@left ?? 'kit.written-draft' !! 'kit.written', title => %recipe<title>, :$into),
        recipe => %recipe<slug>, :$target, folder => ~$into, draft => so(@left), unsettled => @left.Array, files => %files.keys.sort.Array, provenance => digest-of-text(%files{PROVENANCE}));
}

sub stop-if-unsettled(%recipe, Str $target, @left) is export {
    return unless @left;
    stop-with('RIGHTS_UNCLEARED', phrase('kit.left', title => %recipe<title>, target => %LANGUAGE-NAMES{$target}, left => @left.join('; ')), recipe => %recipe<slug>, :$target, unsettled => @left.Array);
}

#| A kit with its signatures beside it.  The signed release names the digest
#| of the provenance, which names every file.
method sign-a-kit($catalogue, %recipe, Str $target, $maker, IO::Path $into) {
    my %provider = own-way($catalogue, %recipe, $target);
    stop-if-unsettled(%recipe, $target, left-to-settle($catalogue, %recipe, %provider, $target));
    my %files      = kit-for($catalogue, %recipe, $target);
    my $provenance = %files{PROVENANCE}.encode;
    my %made       = $maker.implementation(%recipe, $target, %provider, %provider<rights>, :$provenance);
    my $release    = $maker.sign-release(%recipe, $target, $maker.release(%recipe, $target, %provider, %provider<rights>, :$provenance));
    write-whole($into.add(.key), .value) for %files;
    $maker.pack.write-to($into.add(EVIDENCE));
    outcome('EVIDENCE_MADE', phrase('kit.signed', title => %recipe<title>, :$into), recipe => %recipe<slug>, :$target, :$release, |%made, folder => ~$into,
        provenance => digest-of-text(%files{PROVENANCE}));
}

#| Three questions in order: are these the files that were listed, did
#| somebody trusted here sign for that list, and did its checks pass?
method verify-a-kit(IO::Path $folder) {
    my %kit   = examined-kit($folder);
    my %said  = %kit<provenance>;
    my %facts = recipe => %said<recipe>, provenance => %kit<digest>, |(%kit<changed missing added>:p);
    my @apart = (|%kit<changed>.map({ "$_ is changed" }), |%kit<missing>.map({ "$_ is missing" }), |%kit<added>.map({ "$_ was added" }));
    return outcome('KIT_CHANGED', phrase('kit.changed', which => @apart.head(3).join(', ') ~ (@apart > 3 ?? " and {@apart - 3} more" !! '')), :!ok, |%facts) if @apart;
    return outcome('EVIDENCE_MISSING', phrase('kit.nobody-signed'), :!ok, |%facts) unless $folder.add(EVIDENCE).add('manifest.json').f;

    my $trust = SRCPANS::Signing::Trust.load(project => (self.asked.flag('project') // $*CWD).IO);
    my $book  = SRCPANS::Proof::Book.new(pack => SRCPANS::Proof::Pack.read-from($folder.add(EVIDENCE)), :$trust);
    self.signed-for($book, %kit, %facts);
}

method signed-for($book, %kit, %facts) {
    my @signed = $book.statements.grep(*<kind> eq 'release');
    my $ours   = @signed.first({ names-this-kit($book.pack.document(.<subject>), %kit) });
    return outcome('EVIDENCE_INVALID', $book.refused[0]<why>, :!ok, |%facts) if $book.refused.first({ .<finding> eq 'invalid' });
    return outcome('KIT_CHANGED', phrase('kit.other-signature'), :!ok, |%facts) if @signed and not $ours;
    return outcome('EVIDENCE_UNTRUSTED', $book.refused[0]<why> // phrase('kit.nobody-signed'), :!ok, |%facts) without $ours;
    return outcome('EVIDENCE_UNTRUSTED', $ours<why>, :!ok, |%facts) unless $ours<finding> eq 'valid_trusted';

    my $claim    = $book.statements.first({ .<kind> eq 'implementation' and (.<predicate><release_sha256> // '') eq $ours<subject> });
    my $standing = $claim ?? $book.implementation($claim) !! %( standing => 'held', why => phrase('kit.not-passed') );
    return outcome('EVIDENCE_MISSING', "{phrase('kit.not-passed')}: {$standing<why>}", :!ok, |%facts) unless $standing<standing> eq 'evidenced';
    my %it = %kit<provenance><recipe>;
    outcome('VERIFIED', phrase('kit.verified', name => %it<name>, version => %it<version>, target => %LANGUAGE-NAMES{%it<target>}), |%facts, signer => $ours<signer>, checks => $standing<checks>, checked_at => $standing<checked_at>);
}

#| The release it was signed as: this provenance, and the recipe it says.
sub names-this-kit($release, %kit --> Bool) {
    return False without $release;
    return False unless ($release<provenance_sha256> // '') eq %kit<digest>;
    my %it = %kit<provenance><recipe>;
    $release<recipe> eq %it<name> and $release<version> eq %it<version> and $release<target> eq %it<target>;
}
