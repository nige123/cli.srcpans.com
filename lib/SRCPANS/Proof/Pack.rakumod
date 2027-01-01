# Copyright Nige Ltd. Author: Nigel Hamilton.
# Signed statements and what they are about, as a folder that can be carried
# anywhere: iz4-exchange/1.  Its own list of what it holds is not believed.
# Every file is measured, read and named by its own digest first.
#
#     manifest.json   bundles/DIGEST.json   objects/DIGEST
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Signing::Base64;
use SRCPANS::Signing::Statement;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Proof::Pack;

has %.bundles;      # digest => its bytes
has %.objects;      # digest => its bytes

my constant SCHEMA = 'iz4-exchange/1';

#| The one this machine keeps.  Nothing is sent from it.
sub kept-pack-folder(--> IO::Path) is export { private-folder('evidence') }

sub kept-pack(--> SRCPANS::Proof::Pack) is export {
    my $kept = kept-pack-folder();
    $kept.add('manifest.json').f ?? SRCPANS::Proof::Pack.read-from($kept) !! SRCPANS::Proof::Pack.new;
}

method add-bundle(Str $text --> Str)  { my $bytes = $text.encode; my $digest = digest-of-bytes($bytes); %!bundles{$digest} = $bytes; $digest }
method add-object(Blob $bytes --> Str) { my $digest = digest-of-bytes($bytes); %!objects{$digest} = $bytes; $digest }

method object(Str $digest) { %!objects{$digest} }

#| A JSON object by its digest, or nothing when it is not here.
method document(Str $digest) {
    my $bytes = %!objects{$digest} // return Nil;
    read-json($bytes.decode('utf-8'), what => phrase('signing.an-object'));
}

method add-all(SRCPANS::Proof::Pack $other) {
    %!bundles{.key} = .value for $other.bundles;
    %!objects{.key} = .value for $other.objects;
}

method manifest(--> Hash) {
    %(
        schema  => SCHEMA,
        bundles => %!bundles.keys.sort.map({ %( bundle_sha256 => $_, statement_sha256 => digest-of-bytes(payload-of(%!bundles{$_})) ) }).Array,
        objects => %!objects.keys.sort.Array,
    );
}

sub payload-of(Blob $bundle --> Blob) {
    my $said = read-json($bundle.decode('utf-8'), what => phrase('signing.a-bundle'));
    from-base64(~($said<dsseEnvelope><payload> // ''), what => phrase('signing.a-statement'));
}

#| The list goes last, so a pack that was stopped half way is seen to be one.
method write-to(IO::Path $folder) {
    write-bytes($folder.add("bundles/{.key}.json"), .value) for %!bundles;
    write-bytes($folder.add("objects/{.key}"), .value)      for %!objects;
    write-json($folder.add('manifest.json'), self.manifest);
}

sub write-bytes(IO::Path $file, Blob $bytes) {
    return if $file.f and not $file.l and $file.slurp(:bin) eqv $bytes;
    $file.parent.mkdir;
    my $beside = $file.parent.add(".{$file.basename}.{$*PID}.{(^1_000_000_000).pick}");
    LEAVE { try $beside.unlink if $beside.e }
    $beside.spurt($bytes);
    $beside.rename($file);
}

method read-from(IO::Path $folder) {
    stop-with('INVALID_DOCUMENT', phrase('signing.not-a-pack', :$folder)) unless $folder.d and $folder.add('manifest.json').f and not $folder.add('manifest.json').l;
    my %said = read-json-file($folder.add('manifest.json'));
    wrong('signing.pack-list') unless %said.keys.sort eqv <bundles objects schema>.sort and %said<schema> eq SCHEMA;
    wrong('signing.pack-list') unless %said<bundles> ~~ Positional and %said<objects> ~~ Positional;
    wrong('signing.pack-too-large') if %said<bundles> + %said<objects> > MOST-IN-A-PACK;

    my @bundles = %said<bundles>.map({ $_ ~~ Associative ?? ~(.<bundle_sha256> // '') !! '' });
    my @objects = %said<objects>.map(*.Str);
    wrong('signing.pack-list') if (|@bundles, |@objects).first({ $_ !~~ / ^ <[0..9 a..f]> ** 64 $ / }).defined;
    wrong('signing.pack-list') unless @bundles.unique.sort eqv @bundles.Seq and @objects.unique.sort eqv @objects.Seq;
    must-hold-only($folder, @bundles, @objects);

    my $pack = self.new(
        bundles => @bundles.map({ $_ => checked-bytes($folder.add("bundles/$_.json"), $_) }).hash,
        objects => @objects.map({ $_ => checked-bytes($folder.add("objects/$_"), $_) }).hash,
    );
    wrong('signing.pack-list') unless canonical($pack.manifest) eq canonical(%said);
    $pack;
}

#| Nothing unlisted, no links, and no more than an honest pack would hold.
sub must-hold-only(IO::Path $folder, @bundles, @objects) {
    my %listed = |@bundles.map({ "$_.json" => True }), |@objects.map({ $_ => True });
    my @there  = <bundles objects>.map({ $folder.add($_) }).grep(*.e).map({ wrong('signing.pack-link') if .l; |.dir });
    wrong('signing.pack-link') if @there.first({ .l or not .f }).defined;
    wrong('signing.pack-unlisted') if @there.first({ not %listed{.basename} }).defined;
    wrong('signing.pack-too-large') if @there.map(*.s).sum > MOST-PACK-BYTES;
}

sub checked-bytes(IO::Path $file, Str $digest --> Blob) {
    wrong('signing.pack-missing', name => $digest.substr(0, 12)) unless $file.f;
    my $bytes = $file.slurp(:bin);
    wrong('signing.pack-altered', name => $digest.substr(0, 12)) unless digest-of-bytes($bytes) eq $digest;
    $bytes;
}

sub wrong(Str $key, *%with) { stop-with('INVALID_DOCUMENT', phrase($key, |%with)) }
