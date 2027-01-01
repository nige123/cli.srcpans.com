# Copyright Nige Ltd. Author: Nigel Hamilton.
# Signers who exist only in a test: a key each, made here and thrown away,
# a trust list that says what each may do, and the tool that signs.
use v6.d;
use JSON::Fast;

unit class Signers;

has IO::Path $.root is required;
has %.may;                    # name => { role => [scope, …] }
has %.more;                   # anything else the trust list should say

my constant COSIGN = $*HOME.add('.local/share/srcpans-dev/cosign/cosign');

sub cosign-is-here(--> Bool) is export { COSIGN.f }

method make(IO::Path $root, %may, *%more) {
    my $made = self.new(:$root, :%may, :%more);
    $root.add('signing').mkdir;
    await %may.keys.map(-> $name { start { $made.make-key($name) } });
    $made.write-trust;
    $made;
}

method make-key(Str $name, Str :$speaks-for = (%!may{$name}<implement> // %!may{$name}<rely> // %!may{$name}<verify> // %!may{$name}<catalogue>)[0]) {
    my $prefix = $!root.add("signing/$name").Str;
    my $ran = run COSIGN.Str, 'generate-key-pair', '--output-key-prefix', $prefix, :env(%( PATH => %*ENV<PATH>, HOME => ~$!root, COSIGN_PASSWORD => 'a test' )), :out, :err, :in;
    $ran.in.close;
    die $ran.err.slurp(:close) if $ran.exitcode;
    "$prefix.password".IO.spurt("a test\n");
    .IO.chmod(0o600) for "$prefix.key", "$prefix.password";
    "$prefix.json".IO.spurt(to-json({ schema => 'srcpans.signing/1', speaks_for => $speaks-for, key => "$prefix.key", password_file => "$prefix.password" }));
}

method public-key(Str $name --> Str) { $!root.add("signing/$name.pub").slurp }

method write-trust(*%changed) {
    my @signers = %!may.sort(*.key).map({ %( name => .key, public_key => self.public-key(.key), may => .value, |(%changed{.key} // %()) ) });
    self.trust.spurt(to-json({ schema => 'srcpans.trust/1', revision => 'test', signers => @signers, |%!more }));
}

method trust(--> IO::Path) { $!root.add('trust.json') }

method environment(--> Hash) {
    %( SRCPANS_COSIGN => COSIGN.Str, SRCPANS_TRUST => ~self.trust, SRCPANS_SIGNING => ~$!root.add('signing') );
}
