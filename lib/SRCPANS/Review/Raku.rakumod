# Copyright Nige Ltd. Author: Nigel Hamilton.
# What a Raku project says it depends on, and where it is seen in use.
use v6.d;
use SRCPANS::Review::Reading;

unit module SRCPANS::Review::Raku;

my constant WITH-RAKU = set <Test NativeCall Telemetry nqp lib v6 MoarVM::Profiler experimental strict fatal>;
my constant ENDINGS   = <raku rakumod rakutest rakudoc p6 pm6 t pm>;

sub raku-dependencies(IO::Path $folder, $files --> Hash) is export {
    my $meta = $folder.add('META6.json');
    return Nil unless $meta.f;
    my %meta  = read-manifest($meta);
    my @wants = |wanted(%meta<depends>, 'runtime'), |wanted(%meta<build-depends>, 'build'), |wanted(%meta<test-depends>, 'test');
    my %seen  = seen-in($files);
    my @packages = @wants.unique(as => *<name>).map(-> %each { with-its-use(%each, %seen) });
    %( ecosystem => 'raku', manifest => 'META6.json', packages => @packages.Array, unknown => ['what each package brings with it, because META6.json has no lock'] );
}

#| META6 allows a list, or phases that each have one.
sub wanted($depends, Str $kind --> List) {
    given $depends {
        when Associative { .kv.map(-> $phase, $each { |wanted($each ~~ Associative ?? $each<requires> !! $each, $phase eq 'runtime' ?? $kind !! $phase) }).List }
        when Positional  { .map({ one-wanted($_, $kind) }).grep(*.defined).List }
        default          { () }
    }
}

sub one-wanted($each, Str $kind) {
    my $said = $each ~~ Associative ?? $each<name> !! $each;
    return Nil unless $said ~~ Str;
    return Nil if $said.contains(':from<');                        # a C library, or another language's
    my $name = $said.split(':ver<')[0].split(':auth<')[0].split(':api<')[0];
    return Nil if $name (elem) WITH-RAKU;
    my $version = $said ~~ / ':ver<' (<-[>]>+) '>' / ?? ~$0 !! '';
    %( :$name, :$version, :$kind );
}

#| Every module a file asks for, and where.
sub seen-in($files --> Hash) {
    my %seen;
    for $files.texts(ENDINGS) -> %file {
        for %file<text>.lines.kv -> $at, $line {
            my $module = module-in($line);
            %seen{$module}.push(%( file => %file<name>, line => $at + 1 )) if $module;
        }
    }
    %seen;
}

#| The module a line asks for, without its version or author; '' for none.
sub module-in(Str $line --> Str) {
    my ($verb, $module) = $line.words.head(2);
    return '' unless $module and $verb eq any(<use need require>);
    $module.split(';')[0].split(':ver<')[0].split(':auth<')[0];
}

#| A package's modules nearly always carry its name; where they do not, only
#| the installed package could say so, and this does not look there.
sub with-its-use(%package, %seen --> Hash) {
    my $name = %package<name>;
    my @uses = %seen.keys.grep({ $_ eq $name or .starts-with("{$name}::") }).sort.map({ |%seen{$_} });
    %( |%package, uses => @uses.Array, symbols => [], named-in => [], brings => Nil );
}
