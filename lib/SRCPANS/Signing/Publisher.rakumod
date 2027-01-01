# Copyright Nige Ltd. Author: Nigel Hamilton.
# Who published an upstream package, where its archive keeps a signed record
# of it.  PyPI does, for packages published from a known workflow.
#
# It settles one thing: that these very bytes were uploaded by that workflow.
# It is not about the repository's source, or a part taken out of it, and it
# says nothing of whether the software is good.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Signing::Base64;
use SRCPANS::Signing::Cosign;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Signing::Publisher;

my constant BUNDLE  = 'application/vnd.dev.sigstore.bundle.v0.3+json';
my constant PAYLOAD = 'application/vnd.in-toto+json';
my constant PUBLISH = 'https://docs.pypi.org/attestations/publish/v1';
my constant GITHUB  = 'https://token.actions.githubusercontent.com';

#| What is known of who published a file: { finding, why, publisher }.
#|   package     pkg:pypi/NAME, with or without a version
#|   record      the archive's answer, or nothing when it was never asked for;
#|               'none' when the archive said there is none
#|   trust       names the publisher to expect, and Sigstore's authorities
sub publisher-of(IO::Path $file, Str $package, $record, :$trust!, :$cosign = SRCPANS::Signing::Cosign.found --> Hash) is export {
    return finding('unsupported', 'signing.archive-keeps-no-record') unless $package.starts-with('pkg:pypi/');
    return finding('unavailable', 'signing.record-not-asked-for')    without $record;
    return finding('absent', 'signing.no-record')                    if $record eq 'none';
    CATCH { when X::SRCPANS { return %( finding => (.code eq 'UNSUPPORTED_CONTRACT' ?? 'unsupported' !! .code eq 'TOOL_UNAVAILABLE' | 'UNASSESSED' ?? 'unavailable' !! 'invalid'), why => .message ) } }

    my %one         = the-attestation($record);
    my $authorities = $trust.authorities // return finding('unavailable', 'signing.no-authorities');
    return finding('unavailable', 'signing.reason-no-cosign') without $cosign;
    my &is-from = -> Str $identity { $cosign.published(%one<bundle>, :$file, :$identity, :$authorities, issuer => GITHUB, address => PUBLISH) };
    return finding('invalid', 'signing.record-wrong', %one<publisher>) unless is-from('^https://github\.com/');

    my $expected = $trust.publisher-for($package);
    return finding('valid_untrusted', 'signing.publisher-not-named', %one<publisher>) without $expected;
    return finding('valid_untrusted', 'signing.publisher-unexpected', %one<publisher>) unless is-from(identity-of($expected));
    finding('valid_trusted', 'signing.publisher-confirmed', %one<publisher>);
}

sub finding(Str $finding, Str $key, $publisher? --> Hash) {
    %( :$finding, why => phrase($key), |(:$publisher with $publisher) );
}

#| The workflow's whole address up to its branch, with nothing left open.
sub identity-of(%expected --> Str) {
    my &exactly = { .subst(/ <[.+*?()\[\]{}|^$\\]> /, { "\\$_" }, :g) };
    "^https://github\\.com/{exactly(%expected<repository>)}/\\.github/workflows/{exactly(%expected<workflow>)}@refs/";
}

#| PyPI's record as the bundle that Sigstore's own tool reads.  Nothing in it
#| is believed until that tool has checked it, the publisher's name least.
sub the-attestation(Str $record --> Hash) {
    my $said = read-json($record, what => phrase('signing.the-record'));
    unusable() unless $said ~~ Associative and $said<version> eqv 1 and $said<attestation_bundles> ~~ Positional;
    for $said<attestation_bundles>.list -> $from {
        next unless $from<publisher><kind> eq 'GitHub';
        my $one = $from<attestations>.first({ is-a-publish($_) }) // next;
        return %( bundle => as-a-bundle($one), publisher => "github.com/{$from<publisher><repository>}, {$from<publisher><workflow>}" );
    }
    unusable();
}

sub unusable() { stop-with('UNSUPPORTED_CONTRACT', phrase('signing.record-unreadable')) }

sub is-a-publish($one --> Bool) {
    return False unless $one<version> eqv 1 and $one<envelope><statement> ~~ Str:D;
    my $said = read-json(from-base64($one<envelope><statement>, what => phrase('signing.the-record')).decode, what => phrase('signing.the-record'));
    so ($said<predicateType> // '') eq PUBLISH;
}

sub as-a-bundle(%one --> Str) {
    my %material = %one<verification_material>;
    pretty-json(%(
        mediaType            => BUNDLE,
        verificationMaterial => { certificate => { rawBytes => %material<certificate> }, tlogEntries => %material<transparency_entries> },
        dsseEnvelope         => { payload => %one<envelope><statement>, payloadType => PAYLOAD, signatures => [{ sig => %one<envelope><signature> },] },
    ));
}

# ---- The record, kept beside the release it is about

sub record-file(%artefact --> IO::Path) { srcpans-home.add("artefacts/%artefact<sha256>/publisher.json") }

sub kept-record(%artefact) is export {
    my $file = record-file(%artefact);
    $file.f ?? $file.slurp !! Nil;
}

sub keep-record(%artefact, Str $record) is export { write-whole(record-file(%artefact), $record) }

#| The same, for a release srcpans keeps.
sub publisher-of-kept(%provider, :$trust! --> Hash) is export {
    my %artefact = %provider<artefact>;
    my $file     = srcpans-home.add("artefacts/%artefact<sha256>/%artefact<file>");
    return finding('unavailable', 'signing.release-not-here') unless $file.f and digest-of-file($file) eq %artefact<sha256>;
    publisher-of($file, %provider<package>, kept-record(%artefact), :$trust);
}
