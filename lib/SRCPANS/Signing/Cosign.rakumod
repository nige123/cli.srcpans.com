# Copyright Nige Ltd. Author: Nigel Hamilton.
# The line to Cosign, the official Sigstore tool.  It does the signing and
# the checking; srcpans has no cryptography of its own.  Everything here is
# private: it runs with no network, signs only with a key file, and is given
# an empty list of public authorities, so it can ask nobody for anything.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Provider::Worker;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Signing::Cosign;

has IO::Path $.program is required;
has Str $!version;

#| A signing tool with no authorities and no services named in its settings.
my constant NO-AUTHORITIES = '{"mediaType":"application/vnd.dev.sigstore.trustedroot+json;version=0.1"}';
my constant NO-SERVICES    = '{"mediaType":"application/vnd.dev.sigstore.signingconfig.v0.2+json","rekorTlogConfig":{},"tsaConfig":{}}';

#| The one named in SRCPANS_COSIGN, or the one on the PATH, or nothing.
method found() {
    my $named   = %*ENV<SRCPANS_COSIGN>;
    my $program = $named ?? ($named.IO.f && $named.IO.x ?? $named.IO !! Nil) !! on-path('cosign');
    $program.defined ?? self.new(:program($program.absolute.IO)) !! Nil;
}

method wanted() { self.found // stop-with('TOOL_UNAVAILABLE', phrase('signing.no-cosign')) }

method version(--> Str) {
    $!version //= do {
        my %ended = self!run-it(['version', '--json'], {});
        my $said  = try read-json(%ended<out>);
        $said ~~ Associative ?? ~($said<gitVersion> // 'unknown') !! 'unknown';
    }
}

#| Whether this is a version whose answers the tests have seen.
method is-tested(--> Bool) { so self.version eq any(COSIGN-TESTED) }

#| Sign these exact bytes with a key file.  Gives back the bundle's text.
method sign(Blob $statement, IO::Path :$key!, Str :$password! --> Str) {
    must-be-tested(self);
    my %ended = self!run-it(
        -> $folder { ('attest-blob', '--statement', "$folder/statement", '--key', $key.absolute, '--signing-config', "$folder/services", '--bundle', "$folder/bundle", '--yes') },
        { statement => $statement, services => NO-SERVICES },
        gives => 'bundle', env => { COSIGN_PASSWORD => $password },
    );
    %ended<gives> // stop-with('TOOL_UNAVAILABLE', phrase('signing.did-not-sign', why => in-short(%ended<err>)));
}

#| Whether the key made this bundle, about this digest and of this kind.
method agrees(Str $bundle, Str :$key!, Str :$subject!, Str :$address! --> Bool) {
    must-be-tested(self);
    my %ended = self!run-it(
        -> $folder { ('verify-blob-attestation', '--bundle', "$folder/bundle", '--key', "$folder/key", '--type', $address, '--digest', $subject, '--digestAlg', 'sha256',
            '--trusted-root', "$folder/authorities", '--rekor-threshold=0', '--timestamp-threshold=0') },
        { :$bundle, :$key, authorities => NO-AUTHORITIES },
    );
    stop-with('UNASSESSED', phrase('signing.took-too-long')) if %ended<timed-out>;
    %ended<exit> == 0;
}

#| Whether an identity like this one published this file, by a certificate
#| from Sigstore's own authorities and its public log.  All of that is in the
#| bundle and the list of authorities, so nobody is asked.
method published(Str $bundle, IO::Path :$file!, Str :$identity!, Str :$issuer!, Str :$address!, Str :$authorities! --> Bool) {
    must-be-tested(self);
    my %ended = self!run-it(
        -> $folder { ('verify-blob-attestation', '--bundle', "$folder/bundle", '--type', $address, '--trusted-root', "$folder/authorities",
            '--certificate-identity-regexp', $identity, '--certificate-oidc-issuer', $issuer, $file.absolute) },
        { :$bundle, :$authorities },
    );
    stop-with('UNASSESSED', phrase('signing.took-too-long')) if %ended<timed-out>;
    %ended<exit> == 0;
}

sub must-be-tested($cosign) {
    return if $cosign.is-tested;
    stop-with('TOOL_UNAVAILABLE', phrase('signing.untested-cosign', version => $cosign.version, tested => COSIGN-TESTED.join(', ')));
}

#| Run it in a folder of its own that is gone afterwards.
method !run-it($words, %files, Str :$gives, :%env --> Hash) {
    my $folder = private-folder('signing').add("{$*PID}-{(^1_000_000_000).pick}");
    $folder.mkdir;
    LEAVE { .unlink for $folder.dir.grep(*.f); run 'rm', '-rf', '--', ~$folder if $folder.d and $folder.Str.starts-with(~srcpans-home) }
    for %files.kv -> $name, $content { $folder.add($name).spurt($content) }

    my @words = $words ~~ Callable ?? $words(~$folder) !! $words.list;
    my %alone = PATH => '/usr/bin:/bin', HOME => ~$folder, TUF_ROOT => "$folder/tuf", |%env;
    my %ended = run-bounded([|away-from-the-network($folder), ~$!program, |@words], '', seconds => SIGNING-SECONDS, cwd => $folder, env => %alone);
    my $made  = $gives ?? $folder.add($gives) !! Nil;
    %( |%ended, |(gives => $made.slurp if $made.defined and $made.f) );
}

#| It may read this machine and write to its own folder, and reach nobody.
sub away-from-the-network(IO::Path $folder --> List) {
    my $bwrap = sandbox-program() // return ();
    ($bwrap.Str, |<--ro-bind / / --dev /dev --proc /proc --unshare-net --unshare-pid --die-with-parent>, '--bind', ~$folder, ~$folder);
}

#| Cosign's last words, with no folder of ours in them.
sub in-short(Str $said --> Str) {
    ($said.lines.grep({ .contains('rror') }).tail // $said.lines.tail // '').subst(/ '/' \S+ /, '…', :g).substr(0, 200);
}
