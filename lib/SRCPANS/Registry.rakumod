# Copyright Nige Ltd. Author: Nigel Hamilton.
# A line to the organisation's own private registry, when it has one.  It is
# asked only what the registry must know, and never what somebody searched for.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Update::Release;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Registry;

has Str $.address is required;      # with no / at its end
has Str $!key;

submethod BUILD(Str :$!address!, Str :$!key!) {}

#| The one this machine was told about, or nothing.
method configured(--> SRCPANS::Registry) {
    my $address = (%*ENV<SRCPANS_REGISTRY> // '').trim.subst(/ '/'+ $ /, '');
    return Nil unless $address;
    stop-with('INVALID_ARGUMENT', phrase('registry.needs-https', :$address)) unless is-safe-to-ask($address);
    self.new(:$address, key => the-key());
}

method wanted(--> SRCPANS::Registry) {
    self.configured // stop-with('INVALID_ARGUMENT', phrase('registry.none-is-set'));
}

#| A credential crosses a network only inside TLS.
sub is-safe-to-ask(Str $address --> Bool) {
    return False if $address ~~ / <[\s"\\@]> /;
    return True  if $address.starts-with('https://');
    so $address ~~ / ^ 'http://' [ '127.0.0.1' | 'localhost' ] [ ':' \d+ ]? $ /;
}

#| From the environment, or a file nobody else can read; never an argument,
#| which every program on the machine can see.
sub the-key(--> Str) {
    my $said = (%*ENV<SRCPANS_REGISTRY_KEY> // '').trim;
    my $file = (%*ENV<SRCPANS_REGISTRY_KEY_FILE> // $*HOME.add('.config/srcpans/registry-key')).IO;
    $said    = $file.slurp.trim if not $said and $file.f and ($file.mode.Str.parse-base(8) +& 0o077) == 0;
    stop-with('AUTHORITY_INVALID', phrase('registry.no-key')) unless $said ~~ / ^ 'srcpans_' <[0..9 a..f]> ** 64 $ /;
    $said;
}

#| Its answer, when it said yes.  A refusal stops here with its own code.
method ask(Str $path, $body? --> Hash) {
    my $answer = try read-json(self!fetch($path, $body), what => 'the registry’s answer');
    stop-with('SOURCE_UNAVAILABLE', phrase('registry.not-reached', :$!address)) unless is-an-answer($answer);
    return $answer if $answer<ok>;
    stop-with(~($answer<code> // 'INTERNAL_ERROR'), phrase('registry.said-no', message => ~($answer<message> // '')));
}

sub is-an-answer($answer --> Bool) { $answer ~~ Associative and ($answer<schema> // '') eq 'srcpans.registry/1' }

#| What to ask is written where only this person can read it, so the key is
#| not in the list of running programs.  A redirect is not followed.
method !fetch(Str $path, $body --> Str) {
    my $folder = private-folder('asking');
    my $name   = "$*PID-{(^1_000_000_000).pick}";
    my $config = $folder.add("$name.conf");
    my $sent   = $folder.add("$name.json");
    LEAVE { .unlink for ($config, $sent).grep(*.e) }
    $sent.spurt(canonical($body)) with $body;
    $config.spurt(qq:to/ASK/);
        url = "$!address$path"
        header = "Authorization: Bearer $!key"
        {"header = \"Content-Type: application/json\"\ndata-binary = \"\@$sent\"" if $body.defined}
        ASK
    my ($worked, $said) = answer-of('curl', '--disable', '--silent', '--globoff', '--max-time', ~REGISTRY-SECONDS, '--max-filesize', ~MAX-DOCUMENT-BYTES, '--config', ~$config);
    $worked ?? $said !! '';
}

#| Every release this project may see, as the registry says it stands today.
method releases(--> List) { (self.ask('/v1/releases')<releases> // []).List }
