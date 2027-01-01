# Copyright Nige Ltd. Author: Nigel Hamilton.
# What one signed bundle is worth: who signed it, whether that holds, and
# whether their word counts for it here.  It never says the software is good.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Signing::Base64;
use SRCPANS::Signing::Cosign;
use SRCPANS::Signing::Statement;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Signing::Judge;

has $.trust is required;
has $.cosign = SRCPANS::Signing::Cosign.found;

my constant BUNDLE  = 'application/vnd.dev.sigstore.bundle.v0.3+json';
my constant PAYLOAD = 'application/vnd.in-toto+json';

#| { finding, reason, signer, statement, bundle_sha256 }.  finding is one of
#| unsupported, unavailable, invalid, valid_untrusted and valid_trusted.  A
#| fault is never softened into having no signature.
method judged(Blob $bundle --> Hash) {
    my %about = bundle_sha256 => digest-of-bytes($bundle);
    CATCH { when X::SRCPANS { return %( |%about, |worth-of-trouble($_) ) } }
    my %opened = opened($bundle);
    %about<statement> = %opened<statement>;
    %( |%about, |self!worth($bundle.decode, %opened) );
}

sub worth-of-trouble(X::SRCPANS $trouble --> Hash) {
    my $finding = do given $trouble.code {
        when 'UNSUPPORTED_CONTRACT'            { 'unsupported' }
        when 'TOOL_UNAVAILABLE' | 'UNASSESSED' { 'unavailable' }
        default                                { 'invalid'     }
    };
    %( :$finding, reason => $trouble.code, why => $trouble.message );
}

#| The statement inside, and the name of the key that is said to have signed.
sub opened(Blob $bundle --> Hash) {
    my $text = try $bundle.decode('utf-8');
    stop-with('INVALID_DOCUMENT', phrase('signing.not-utf-8')) without $text;
    my %said = as-an-object(read-json($text, what => phrase('signing.a-bundle')));
    stop-with('UNSUPPORTED_CONTRACT', phrase('signing.another-bundle')) unless (%said<mediaType> // '') eq BUNDLE and %said<dsseEnvelope> ~~ Associative;

    my %envelope   = %said<dsseEnvelope>;
    my @signatures = (%envelope<signatures> // []).list;
    stop-with('UNSUPPORTED_CONTRACT', phrase('signing.another-bundle')) unless (%envelope<payloadType> // '') eq PAYLOAD;
    stop-with('INVALID_DOCUMENT', phrase('signing.one-signature')) unless @signatures == 1;
    my $hint = (%said<verificationMaterial> // {})<publicKey><hint>;
    stop-with('UNSUPPORTED_CONTRACT', phrase('signing.signed-without-a-key')) without $hint;
    my $payload = from-base64(~(%envelope<payload> // ''), what => phrase('signing.a-statement'));
    %( statement => read-statement($payload), hint => ~$hint, :$payload );
}

sub as-an-object($value --> Hash) {
    stop-with('INVALID_DOCUMENT', phrase('signing.not-a-statement')) unless $value ~~ Associative;
    $value;
}

method !worth(Str $bundle, %opened --> Hash) {
    my %statement = %opened<statement>;
    my $signer    = $!trust.signer-for(%opened<hint>);
    return finding('unavailable', 'KEY_NOT_KNOWN') without $signer;
    return finding('unavailable', 'NO_COSIGN')     without $!cosign;
    return finding('invalid', 'SIGNATURE_WRONG', $signer) unless $!cosign.agrees(
        $bundle,
        key     => $signer<public_key>,
        subject => %statement<subject>,
        address => address-of(%statement<kind>),
    );
    finding('valid_trusted', Nil, $signer);
}

#| What to say for each reason a signature does not count.
my constant %WHY = %(
    KEY_NOT_KNOWN   => 'signing.reason-key-not-known',
    NO_COSIGN       => 'signing.reason-no-cosign',
    SIGNATURE_WRONG => 'signing.reason-signature-wrong',
    KEY_REVOKED     => 'signing.reason-key-revoked',
    KEY_EXPIRED     => 'signing.reason-key-expired',
    ROLE_NOT_GIVEN  => 'signing.reason-role-not-given',
    SCOPE_NOT_GIVEN => 'signing.reason-scope-not-given',
);

sub finding(Str $finding, $reason, $signer? --> Hash) {
    %( :$finding, |(:$reason with $reason), |(signer => $signer<name> with $signer), |(why => phrase(%WHY{$_}) with $reason) );
}

#| Whether the signer's word counts for what this is about.  Kept apart from
#| the signature, because what a report is about is in another statement.
method weighed(%judged, Str $about, Str :$as = %judged<statement><kind> // '' --> Hash) {
    return %judged unless %judged<finding> eq 'valid_trusted';
    my $signer = $!trust.signers.first(*<name> eq %judged<signer>);
    my $reason = $!trust.why-not($signer, $as, $about);
    return %judged without $reason;
    %( |%judged, |finding('valid_untrusted', $reason, $signer) );
}
