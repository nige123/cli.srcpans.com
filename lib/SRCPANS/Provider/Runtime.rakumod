# Copyright Nige Ltd. Author: Nigel Hamilton.
# Which Raku this is, and which one a trial should run in.  srcpans itself
# may be compiled with Raku++ for speed, while the project it serves runs on
# Rakudo.  A trial says something about the project only when it runs where
# the project does, so then Raku code is tried in Rakudo, in the worker.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Home;
use SRCPANS::Document;
use SRCPANS::Provider::Worker;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Provider::Runtime;

#| What the worker needs to run the native adapters in Rakudo.
#| tools/build-binary reads this list to put the same files in the binary.
my constant NATIVE-FILES = <
    SRCPANS/Settings.rakumod
    SRCPANS/Failure.rakumod
    SRCPANS/Words/Catalogues.rakumod
    SRCPANS/Words/Dictionary.rakumod
    SRCPANS/Words/EN/Provider.rakumod
    SRCPANS/Provider/Native.rakumod
>;

#| Adapters that need nothing but Raku, so either compiler can run them.
my constant PLAIN-RAKU = <raku-batch raku-rotor>;

my constant %NATIVE-ROUTINES = %(
    'raku-batch'        => 'batch-natively',
    'raku-rotor'        => 'rotor-by-default',
    'raku-text-csv'     => 'read-csv',
    'raku-cro-template' => 'render-cro-template',
);

sub is-rakudo(--> Bool) is export { $*RAKU.compiler.name eq 'rakudo' }

#| Whether a Raku provider is tried in Rakudo rather than in this process.
sub is-tried-in-rakudo(Str $adapter --> Bool) is export {
    return False if is-rakudo();
    return False without %NATIVE-ROUTINES{$adapter};
    return True if on-path('raku');
    return False if $adapter eq any(PLAIN-RAKU);
    stop-with('RUNTIME_MISSING', phrase('provider.this-operation-runs-on-rakudo'), runtime => 'raku');
}

sub answers-from-rakudo(Str $adapter, @many --> List) is export {
    ask-worker-many('raku', "SRCPANS::Provider::Native#%NATIVE-ROUTINES{$adapter}", @many, code => native-library());
}

#| The Raku that trials run in, by name unless it is Rakudo.
sub raku-in-use(--> Str) is export {
    return $*RAKU.compiler.version.Str if is-rakudo();
    my $rakudo = on-path('raku');
    return "{$*RAKU.compiler.name} {$*RAKU.compiler.version}" without $rakudo;
    run($rakudo.Str, '-e', 'print $*RAKU.compiler.version', :out, :!err).out.slurp(:close);
}

#| The native adapters as files Rakudo can load.  A compiled srcpans carries
#| them and puts them beside its other private files; a checkout has them.
sub native-library(--> IO::Path) {
    my @carried = NATIVE-FILES.map({ %?RESOURCES{"workers/native/$_"} });
    return $?FILE.IO.parent.parent.parent if @carried.grep({ not is-there($_) });

    my @texts  = @carried.map(*.IO.slurp);
    my $folder = srcpans-home().add('native').add(digest-of-text(@texts.join("\0")).substr(0, 16));
    for NATIVE-FILES.list Z @texts -> ($name, $text) {
        my $file = $folder.add($name);
        write-whole($file, $text) unless $file.f;
    }
    $folder;
}

sub is-there($resource --> Bool) { so $resource.defined && $resource.IO.f }
