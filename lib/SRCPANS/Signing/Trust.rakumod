# Copyright Nige Ltd. Author: Nigel Hamilton.
# Whose signature counts, for what.  The list is kept outside the project,
# where neither the project nor an agent working in it writes, and nothing
# that arrives with evidence can add to it.
#
#     { "schema": "srcpans.trust/1", "revision": "2027-01-01",
#       "signers": [ { "name": "Dispatch CI", "public_key": "-----BEGIN PUBLIC KEY-----…",
#                      "may": { "verify": ["dispatch.example"] }, "until": "…", "revoked": false } ],
#       "needs":   { "implementation": ["conformance"], "reliance": [] },
#       "consumers": { "dispatch.example": ["promise:…"] },
#       "suites": ["…"], "fresh_for_days": 90,
#       "publishers": { "pkg:pypi/NAME": { "repository": "OWNER/NAME", "workflow": "release.yml" } },
#       "authorities": "/path/to/trusted_root.json", "adopt_needs": ["publisher", "evidence"] }
use v6.d;
use Digest::SHA256::Native;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Signing::Base64;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Signing::Trust;

has %.said is required;
has DateTime $.now = DateTime.now(:0timezone);
has %!by-hint;

my constant ROLES  = <declare implement rely verify release catalogue>;
my constant FIELDS = <schema revision signers needs consumers suites fresh_for_days publishers authorities adopt_needs>;
my constant WANTS  = <publisher evidence>;

#| What a signer must be allowed to do, to make each kind of statement.
my constant %ROLE-FOR = %( promise => 'declare', implementation => 'implement', reliance => 'rely', verification => 'verify', release => 'release', catalogue => 'catalogue' );

sub trust-file(IO::Path $project? --> IO::Path) is export {
    my $file = (%*ENV<SRCPANS_TRUST> // $*HOME.add('.config/srcpans/trust.json')).IO;
    if $project.defined and $file.e and $file.resolve.Str.starts-with($project.resolve.Str ~ '/') {
        stop-with('AUTHORITY_INVALID', phrase('signing.trust-in-the-project'));
    }
    $file;
}

#| The list on this machine.  With none, nobody is trusted, which is said.
method load(IO::Path :$project, *%rest) {
    my $file = trust-file($project);
    self.from-said($file.f ?? read-json-file($file) !! { schema => 'srcpans.trust/1', revision => 'none', signers => [] }, |%rest);
}

method from-said(%said, *%rest) {
    my $wrong = ((%said<schema> // '') ne 'srcpans.trust/1' or so %said.keys.first({ $_ eq none(FIELDS) }) or %said<signers> !~~ Positional);
    stop-with('INVALID_DOCUMENT', phrase('signing.trust-not-read')) if $wrong;
    stop-with('INVALID_DOCUMENT', phrase('signing.trust-not-read')) if (%said<adopt_needs> // []).list.first({ $_ eq none(WANTS) }).defined;
    for %said<signers>.list -> $signer {
        my $is-whole = ($signer<may> ~~ Associative and not $signer<may>.keys.first({ $_ eq none(ROLES) }));
        stop-with('INVALID_DOCUMENT', phrase('signing.trust-not-read')) unless $is-whole and $signer<name> and $signer<public_key>;
    }
    self.new(:%said, |%rest);
}

method signers(--> List)   { %!said<signers>.list }
method revision(--> Str)   { ~(%!said<revision> // 'none') }
method is-empty(--> Bool)  { not %!said<signers>.elems }
method fresh-for(--> Int)  { (%!said<fresh_for_days> // EVIDENCE-DAYS).Int }

#| Whether a new adoption has to have this before it may be approved.
method wants(Str $what --> Bool) { so (%!said<adopt_needs> // []).list.first(* eq $what) }

#| The one who should have published a package, whatever its version.
method publisher-for(Str $package) {
    my $found = (%!said<publishers> // {}){$package.split('@')[0]};
    ($found<repository> and $found<workflow>) ?? $found !! Nil;
}

#| Sigstore's list of its own authorities, kept where this list says.
method authorities() {
    my $file = (%!said<authorities> // return Nil).IO;
    $file.f ?? $file.slurp !! Nil;
}

#| The signer whose key a bundle names.  A bundle names a key; only this list
#| says whose it is.
method signer-for(Str $hint) {
    %!by-hint ||= self.signers.map({ hint-for(.<public_key>) => $_ });
    %!by-hint{$hint};
}

#| Cosign's name for a key: the SHA-256 of its plain form, in base64.
sub hint-for(Str $pem --> Str) is export {
    my $inside = $pem.lines.grep({ .trim and not .starts-with('-----') }).map(*.trim).join;
    my $digest = sha256-hex(from-base64($inside, what => phrase('signing.a-public-key')));
    to-base64(Blob.new($digest.comb(2).map({ :16($_) })));
}

#| Why this signer's word does not count for this, or nothing when it does.
#| A key has no trusted clock, so one that is taken back is taken back for
#| everything it ever signed.
method why-not(%signer, Str $kind, Str $about) {
    return 'KEY_REVOKED' if %signer<revoked>;
    return 'KEY_EXPIRED' if %signer<until> and DateTime.new(%signer<until>) < $!now;
    my $role = %ROLE-FOR{$kind};
    return 'ROLE_NOT_GIVEN'  unless %signer<may>{$role};
    return 'SCOPE_NOT_GIVEN' unless %signer<may>{$role}.list.first({ covers($_, $about) });
    Nil;
}

#| 'dispatch.example' covers itself and 'dispatch.example/anything'.
sub covers(Str $scope, Str $name --> Bool) { $name eq $scope or $name.starts-with("$scope/") }

#| The checks that must have passed, decided here and never by the report.
method needed-for(Str $kind, Str $about --> List) {
    my @always = $kind eq 'reliance' ?? () !! NEEDED-CHECKS;
    my @also   = (%!said<needs>{$kind} // ()).list;
    my @theirs = (%!said<consumers> // {}).pairs.grep({ covers(.key, $about) }).map({ |.value.list });
    (|@always, |@also, |@theirs).unique.List;
}

#| Whether anybody here was ever named to say this kind of thing.  One whose
#| key was taken back still counts: it is then wanted, and cannot be had.
method expects(Str $role --> Bool) { so self.signers.first(*<may>{$role}) }

#| A suite nobody here named is not known to test the promise.  With none
#| named, the recipe's own is used and the reader is told which it was.
method takes-suite(Str $digest --> Bool) { not %!said<suites> or so $digest eq any(%!said<suites>.list) }
