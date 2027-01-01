# Copyright Nige Ltd. Author: Nigel Hamilton.
# The key this machine signs with, by the name of its profile.  The profile
# says where the key and its password are kept; neither is ever shown, put in
# a project, or given to code that is being tried.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Signing::Cosign;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Signing::Profile;

has Str $.name is required;
has Str $.speaks-for is required;      # whose word this is: dispatch.example
has IO::Path $.key is required;
has IO::Path $!password-file is built;

method folder(--> IO::Path) { (%*ENV<SRCPANS_SIGNING> // $*HOME.add('.config/srcpans/signing')).IO }

method named(Str $name, IO::Path :$project) {
    stop-with('INVALID_ARGUMENT', phrase('signing.no-profile', :$name, folder => self.folder)) unless $name ~~ / ^ <[a..z]> <[a..z 0..9 -]>* $ / and self.folder.add("$name.json").f;
    my %said = read-json-file(self.folder.add("$name.json"));
    my $key  = (%said<key> // '').IO;
    stop-with('INVALID_DOCUMENT', phrase('signing.profile-not-read', :$name)) unless %said<schema> eq 'srcpans.signing/1' and %said<speaks_for> and $key.f;
    for $key, (%said<password_file> // $key).IO -> $secret {
        stop-with('AUTHORITY_INVALID', phrase('signing.key-in-the-project')) if $project.defined and $secret.resolve.Str.starts-with($project.resolve.Str ~ '/');
        stop-with('AUTHORITY_INVALID', phrase('signing.key-is-open', file => $secret.basename)) if $secret.mode.Str.substr(*-2) ne '00';
    }
    self.new(:$name, speaks-for => ~%said<speaks_for>, :$key, |(password-file => .IO with %said<password_file>));
}

#| The files nobody else's code may see while this one is in use.
method secrets(--> List) { ($!key, $!password-file).grep(*.defined).List }

method sign(Blob $statement --> Str) {
    my $password = $!password-file.defined ?? $!password-file.slurp.chomp !! (%*ENV<COSIGN_PASSWORD> // '');
    SRCPANS::Signing::Cosign.wanted.sign($statement, key => $!key, :$password);
}
