# Copyright Nige Ltd. Author: Nigel Hamilton.
# What a JavaScript or TypeScript project depends on, what each package
# brings with it, and which parts of it are used.
use v6.d;
use SRCPANS::Review::Reading;

unit module SRCPANS::Review::NPM;

my constant ENDINGS  = <js mjs cjs jsx ts tsx mts cts vue svelte>;
my constant SETTINGS = <json yml yaml toml babelrc eslintrc prettierrc npmrc>;
my %KINDS = dependencies => 'runtime', optionalDependencies => 'runtime', peerDependencies => 'runtime', devDependencies => 'build';

sub npm-dependencies(IO::Path $folder, $files --> Hash) is export {
    my $manifest = $folder.add('package.json');
    return Nil unless $manifest.f;
    my %manifest = read-manifest($manifest);
    my %locked   = locked-packages($folder);
    my %code     = what-the-code-says($files);
    my $settings = settings-text($folder, %manifest);
    my @packages = %KINDS.keys.sort.map(-> $part { |names-in(%manifest{$part}, %KINDS{$part}) }).unique(as => *<name>)
        .map(-> %each { with-its-use(%each, %locked, %code, $settings) }).sort(*<name>);
    %( ecosystem => 'npm', manifest => 'package.json', packages => @packages.Array, node => oldest-node(%manifest), unknown => what-is-unknown(%manifest, %locked, %code).Array );
}

sub names-in($part, Str $kind --> List) {
    return () unless $part ~~ Associative;
    $part.keys.sort.map({ %( name => $_, version => ~$part{$_}, :$kind ) }).List;
}

#| The oldest Node.js the project says it runs on, or nothing.
sub oldest-node(%manifest --> Str) {
    my $said = %manifest<engines> ~~ Associative ?? (%manifest<engines><node> // '').Str !! '';
    my @each = $said.comb(/ \d+ [ '.' \d+ ]? /).grep({ $said.contains($_) });
    @each ?? @each.sort({ .split('.')».Int.List }).head !! Str;
}

sub what-is-unknown(%manifest, %locked, %code --> List) {
    (
        |('what each package brings with it: there is no package-lock.json of version 2 or 3' unless %locked),
        |("{%code<dynamic>} place{'s' if %code<dynamic> != 1} load a package by a name worked out as it runs" if %code<dynamic>),
        |('the other packages of this workspace' if %manifest<workspaces>),
    ).List;
}

# ---- What is installed

sub locked-packages(IO::Path $folder --> Hash) {
    my $lock = $folder.add('package-lock.json');
    return %() unless $lock.f;
    my $packages = read-manifest($lock)<packages>;
    $packages ~~ Associative ?? $packages.hash !! %();
}

#| Where a package asked for from here is found: beside, then further out.
sub place-of(Str $name, Str $from, %locked) {
    my $here = $from;
    loop {
        my $place = ($here ?? "$here/" !! '') ~ "node_modules/$name";
        return $place if %locked{$place}:exists;
        return Nil unless $here;
        my $cut = $here.rindex('/node_modules/');
        $here = $cut.defined ?? $here.substr(0, $cut) !! '';
    }
}

#| How many other packages come with this one, each counted once.
sub brings(Str $name, %locked) {
    my $first = place-of($name, '', %locked);
    return Nil without $first;
    my %been = $first => True;
    my @left = $first;
    while @left {
        my $here = @left.shift;
        for ((%locked{$here}<dependencies> // {}).keys.sort) -> $next {
            my $place = place-of($next, $here, %locked);
            next if not $place.defined or %been{$place};
            %been{$place} = True;
            @left.push($place);
        }
    }
    %been.elems - 1;
}

# ---- What is used

#| Each package the code names: where, and which of its parts.
sub what-the-code-says($files --> Hash) {
    my %uses;
    my %symbols;
    my $dynamic = 0;
    for $files.texts(ENDINGS) -> %file {
        next unless %file<text>.contains('import' | 'require' | 'from');
        $dynamic += %file<text>.comb(/ << ['require' | 'import'] \s* '(' \s* <-[\s'"`)]> /).elems;
        for loads-in(%file<text>) -> %load {
            my $package = package-of(%load<from>);
            next without $package;
            %uses{$package}.push(%( file => %file<name>, line => %file<text>.substr(0, %load<at>).comb("\n").elems + 1 ));
            %symbols{$package}.append(parts-of(%load, %file<text>, $package));
        }
    }
    %( :%uses, :%symbols, :$dynamic );
}

#| Every import and require with a name written out.
sub loads-in(Str $text --> List) {
    my @loads;
    for $text.match(/ << ['import' | 'export'] \s+ (<-['";]>+?) \s* << 'from' \s* <['"]> (<-['"\n]>+) <['"]> /, :g) -> $m { @loads.push(%( clause => ~$m[0], from => ~$m[1], at => $m.from )) }
    for $text.match(/ << 'import' \s* '('? \s* <['"]> (<-['"\n]>+) <['"]> /, :g) -> $m { @loads.push(%( clause => '', from => ~$m[0], at => $m.from )) }
    for $text.match(/ [ (<-[=;\n(]>+) '=' \s* ]? << 'require' \s* '(' \s* <['"]> (<-['"\n]>+) <['"]> \s* ')' [ '.' (\w+) ]? /, :g) -> $m {
        @loads.push(%( clause => ($m[0] // '').Str.subst(/ ^ \s* ['const' | 'let' | 'var'] \s+ /, ''), from => ~$m[1], at => $m.from, part => ($m[2] // '').Str ));
    }
    @loads.List;
}

#| `lodash/chunk` is lodash; `./here` and `node:fs` are nobody's package.
sub package-of(Str $from) {
    return Nil if $from.starts-with('.' | '/' | 'node:' | '#');
    my @steps = $from.split('/');
    $from.starts-with('@') ?? @steps.head(2).join('/') !! @steps[0];
}

#| The parts of a package one import takes.  `*` stands for a use this
#| cannot read, so nobody mistakes a part for the whole.
sub parts-of(%load, Str $text, Str $package --> List) {
    my $inside = %load<from>.substr($package.chars).subst(/ ^ '/' /, '').subst(/ '.' \w+ $ /, '');
    return ($inside,) if $inside;
    return (%load<part>,) if %load<part>;
    my $clause = %load<clause>.trim;
    return ('*',) unless $clause;

    my @named = $clause ~~ / '{' (<-[}]>*) '}' / ?? (~$0).split(',').map({ .trim.subst(/ ^ 'type' \s+ /, '').split(/ \s+ 'as' \s+ | \s* ':' \s* /)[0] }).grep(*.chars) !! ();
    my $whole = $clause.subst(/ '{' <-[}]>* '}' /, '').subst(/ '*' \s+ 'as' \s+ /, '').subst(',', '', :g).trim;
    return @named.List unless $whole ~~ / ^ <[\w$]>+ $ /;
    my @after = $text.comb(/ <!after <[\w.$]>> $whole [ '.' \w+ | '(' ] /).map({ .ends-with('(') ?? '(itself)' !! .substr($whole.chars + 1) });
    (|@named, |(@after || '*')).unique.List;
}

# ---- Named by a script or a setting

sub settings-text(IO::Path $folder, %manifest --> Str) {
    my @files = (try $folder.dir.grep({ .f and not .l and .s < 200_000 })) // ();
    my @wanted = @files.grep({ .basename.contains('.config.' | 'rc') or .basename.starts-with('tsconfig') or .extension eq any(SETTINGS) })
        .grep({ .basename eq none(<package.json package-lock.json>) });
    my %rest = %manifest.grep({ .key eq none(%KINDS.keys) });
    (|@wanted.map({ (try .slurp) // '' }), |%rest.values.map({ .raku })).join("\n");
}

#| ESLint, Babel and Prettier let a setting drop the part of a name they all
#| share: `react` is eslint-plugin-react.  Matching it loosely errs towards
#| keeping a package, which is the safer mistake.
sub short-names(Str $name --> List) {
    return ($name.split('/')[0],) if $name ~~ / ^ '@' .+ '/' ['eslint-plugin' | 'eslint-config'] $ /;
    $name ~~ / ['eslint-plugin-' | 'eslint-config-' | 'eslint-import-resolver-' | 'babel-plugin-' | 'babel-preset-' | 'prettier-plugin-'] (.+) $ / ?? (~$0,) !! ();
}

sub with-its-use(%package, %locked, %code, Str $settings --> Hash) {
    my $name    = %package<name>;
    my $place   = place-of($name, '', %locked);
    my %there   = $place.defined ?? %locked{$place}.hash !! %();
    my $tools   = %there<bin>;
    my @tools   = $tools ~~ Associative ?? $tools.keys !! $tools ?? ($name.split('/').tail,) !! ();
    my @named   = ($name, |@tools, |short-names($name)).unique.grep(-> $word { $settings ~~ / <!after <[\w\-]>> $word <!before <[\w\-]>> / });
    %(
        |%package,
        version  => %there<version> // %package<version>,
        uses     => (%code<uses>{$name} // []).Array,
        symbols  => (%code<symbols>{$name} // []).unique.sort.Array,
        named-in => @named.Array,
        brings   => %locked ?? brings($name, %locked) !! Nil,
    );
}
