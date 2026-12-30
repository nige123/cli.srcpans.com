# Copyright Nige Ltd. Author: Nigel Hamilton.
# Brings an upstream release onto this machine once, checks it is the one
# that was reviewed, and keeps it.  Running an application never does this.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Rights;
use SRCPANS::Provider::Worker;

unit module SRCPANS::Provider::Artefact;

sub keep-artefact(%provider, %policy, Bool :$offline) is export {
    my $artefact = %provider<artefact>;
    return without $artefact;
    return if srcpans-home.add('artefacts').add($artefact<sha256>).add('files').d and kept-artefact($artefact);

    check-permission($_, %provider, %policy) for <fetch install>;
    stop-with('ARTEFACT_MISSING', "{$artefact<file>} is not on this machine, and --offline says not to fetch it.") if $offline;
    unpack(fetched($artefact), $artefact);
}

sub fetched(%artefact --> IO::Path) {
    stop-with('INVALID_DOCUMENT', 'A release is fetched over https only.') unless %artefact<url>.starts-with('https://');
    my $file  = private-folder('incoming').add(%artefact<sha256>);
    my %ended = run-bounded(['curl', '-sSf', '--proto', '=https', '--max-filesize', '50000000', '-o', $file.Str, '--', %artefact<url>], '', seconds => 60);
    stop-with('ARTEFACT_MISSING', "{%artefact<file>} could not be fetched. Check the network and prepare again.") if %ended<exit>;
    return $file if digest-of-file($file) eq %artefact<sha256>;
    $file.unlink;
    stop-with('PROVIDER_CHANGED', "What was fetched for {%artefact<file>} is not the release that was reviewed. Nothing was kept.");
}

#| Unpacked beside its place and moved there whole, once it is right.
sub unpack(IO::Path $archive, %artefact) {
    my $place  = private-folder('artefacts').add(%artefact<sha256>);
    my $beside = private-folder('incoming').add("%artefact<sha256>.$*PID");
    $beside.mkdir;
    my %ended = run-bounded(['python3', '-I', '-m', 'zipfile', '-e', $archive.Str, $beside.Str], '', seconds => 60);
    if %ended<exit> or tree-digest($beside) ne %artefact<tree_sha256> {
        stop-with('PROVIDER_CHANGED', "{%artefact<file>} did not unpack to the files that were reviewed. Nothing was kept.");
    }
    $place.mkdir;
    $archive.rename($place.add(%artefact<file>));
    $beside.rename($place.add('files'));
}
