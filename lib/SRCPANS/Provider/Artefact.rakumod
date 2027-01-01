# Copyright Nige Ltd. Author: Nigel Hamilton.
# Brings an upstream release onto this machine once, checks it is the one
# that was reviewed, and keeps it.  Running an application never does this.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Rights;
use SRCPANS::Provider::Worker;
use SRCPANS::Signing::Publisher;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Provider::Artefact;

sub keep-artefact(%provider, %policy, Bool :$offline) is export {
    my $artefact = %provider<artefact>;
    return without $artefact;
    return if srcpans-home.add('artefacts').add($artefact<sha256>).add('files').d and kept-artefact($artefact);

    check-permission($_, %provider, %policy) for <fetch install>;
    stop-with('ARTEFACT_MISSING', phrase('provider.is-not-on-this-machine', file => $artefact<file>)) if $offline;
    unpack(fetched($artefact), $artefact);
    ask-who-published(%provider) if (%provider<package> // '').starts-with('pkg:pypi/');
}

#| PyPI's own record of who uploaded it, asked of PyPI, where the release came
#| from.  Not getting an answer is no trouble, and is not taken for a no.
sub ask-who-published(%provider) {
    my ($name, $version) = %provider<package>.subst('pkg:pypi/', '').split('@');
    my %ended = run-bounded(
        ['curl', '-sS', '--proto', '=https', '--max-filesize', '5000000', '-w', '\n%{http_code}', '--', "https://pypi.org/integrity/$name/$version/%provider<artefact><file>/provenance"],
        '',
        seconds => 30,
    );
    return if %ended<exit>;
    given %ended<out>.lines.tail {
        when '200' { keep-record(%provider<artefact>, %ended<out>.lines.head(*-1).join("\n")) }
        when '404' { keep-record(%provider<artefact>, 'none') }
    }
}

sub fetched(%artefact --> IO::Path) {
    stop-with('INVALID_DOCUMENT', phrase('provider.a-release-is-fetched-over')) unless %artefact<url>.starts-with('https://');
    my $file  = private-folder('incoming').add(%artefact<sha256>);
    my %ended = run-bounded(
        ['curl', '-sSf', '--proto', '=https', '--max-filesize', '50000000', '-o', $file.Str, '--', %artefact<url>],
        '',
        seconds => 60,
    );
    stop-with('ARTEFACT_MISSING', phrase('provider.could-not-be-fetched-check', file => %artefact<file>)) if %ended<exit>;
    return $file if digest-of-file($file) eq %artefact<sha256>;
    $file.unlink;
    stop-with('PROVIDER_CHANGED', phrase('provider.what-was-fetched', file => %artefact<file>));
}

#| Unpacked beside its place and moved there whole, once it is right.
sub unpack(IO::Path $archive, %artefact) {
    my $place  = private-folder('artefacts').add(%artefact<sha256>);
    my $beside = private-folder('incoming').add("%artefact<sha256>.$*PID");
    $beside.mkdir;
    my %ended = run-bounded(['python3', '-I', '-m', 'zipfile', '-e', $archive.Str, $beside.Str], '', seconds => 60);
    if %ended<exit> or tree-digest($beside) ne %artefact<tree_sha256> {
        stop-with('PROVIDER_CHANGED', phrase('provider.did-not-unpack', file => %artefact<file>));
    }
    $place.mkdir;
    $archive.rename($place.add(%artefact<file>));
    $beside.rename($place.add('files'));
}
