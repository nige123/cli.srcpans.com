# Copyright Nige Ltd. Author: Nigel Hamilton.
# INVARIANT respect-authors.srcpans.com lives here in code.
# What travels with a recipe's code: licences word for word, a NOTICE of whose
# work it is, a README, its tests, and the file its language installs it by.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Kit::Source;
use SRCPANS::Rights;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Kit::Papers;

#| The test each language runs, and where it is kept.
my constant %TESTS = %(
    raku       => %( file => 't/cases.rakutest', run => 'raku -Ilib t/cases.rakutest' ),
    perl       => %( file => 't/cases.t',        run => 'prove -l t'                  ),
    python     => %( file => 't/test_cases.py',  run => 'python3 -B t/test_cases.py'  ),
    javascript => %( file => 't/cases.test.js',  run => 'node --test'                 ),
);
my constant %TEMPLATES = %( raku => 'test.raku', perl => 'test.pl', python => 'test.py', javascript => 'test.js' );

#| %kit is what Kit::Folder has worked out:
#|   name title problem language routine version url licence notice origin
#|   authors holders promise example gaps cases intent draft elsewhere
sub papers-for(%kit --> Hash) is export {
    %(
        |licences-for(%kit),
        'NOTICE'         => notice-of(%kit),
        'README.md'      => readme-of(%kit),
        'IZ4'            => %kit<intent>,
        't/cases.json'   => pretty-json(%( cases => %kit<cases> )) ~ "\n",
        %TESTS{%kit<language>}<file> => test-of(%kit),
        |package-file(%kit),
    );
}

sub text-in(Str $resource --> Str) { %?RESOURCES{$resource}.IO.slurp }

#| The texts as their authors wrote them.  LICENSE is the one the code is
#| under; what we wrote around it is Apache-2.0.
sub licences-for(%kit --> Hash) {
    my $apache = text-in('licences/Apache-2.0.txt');
    return %( 'LICENSE' => $apache, 'LICENSES/Apache-2.0.txt' => $apache ) if %kit<licence> eq 'Apache-2.0' and not %kit<origin>;
    %( 'LICENSE' => %kit<notice>, "LICENSES/{%kit<licence>}.txt" => %kit<notice>, 'LICENSES/Apache-2.0.txt' => $apache );
}

sub licence-in-full(%kit --> Str) is export {
    %kit<licence> eq 'Apache-2.0' ?? 'Apache-2.0' !! "%kit<licence> AND Apache-2.0";
}

#| Whose work this is.  An owner is named only when that is settled.
sub notice-of(%kit --> Str) {
    my @said = "%kit<name> %kit<version>, in %kit<language>", '';
    with %kit<origin> {
        my $what = phrase('kit.notice-made-from', symbol => .<symbol>, path => .<path>, repository => .<repository>);
        @said.append: $what, "{.<repository>}/blob/{.<commit>}/{.<path>}", phrase('kit.notice-theirs', authors => %kit<authors>.join(', '), licence => %kit<licence>), '', |%kit<notice>.trim.lines, '';
    }
    @said.append: |%kit<holders>.map({ "Copyright {.<holder>}: {.<covers>}" }), '' if %kit<holders>;
    @said.append: phrase('kit.notice-around'), '', phrase('kit.cooked', url => %kit<url>);
    @said.join("\n") ~ "\n";
}

sub test-of(%kit --> Str) {
    my $mark = comment-mark(%kit<language>);
    my $text = text-in("kit/%TEMPLATES{%kit<language>}").subst('%PROMISE%', %kit<promise><id>, :g).subst('%ROUTINE%', %kit<routine>, :g).subst('%TITLED%', titled(%kit<name>), :g).subst('%PACKAGE%', %kit<name>.subst('-', '_', :g), :g);
    "$text\n$mark SPDX-License-Identifier: Apache-2.0\n$mark {phrase('kit.cooked', url => %kit<url>)}\n";
}

sub how-to-test(Str $language --> Str) is export { %TESTS{$language}<run> }

# ---- README

sub readme-of(%kit --> Str) {
    my @parts =
        "# %kit<title>",
        |("{phrase('kit.readme-draft')}\n>\n" ~ %kit<draft>.map({ "> - $_" }).join("\n") if %kit<draft>),
        %kit<problem>,
        "**{phrase('kit.always')}** %kit<promise><always>",
        "{%kit<example><words>}.".subst(/ '.'+ $ /, '.'),
        "## {phrase('kit.use-it')}",
        "```%kit<language>\n{how-to-call(%kit)}\n```",
        what-it-expects(%kit),
        phrase('kit.stands-alone'),
        "## {phrase('kit.test-it')}",
        "```sh\n{how-to-test(%kit<language>)}\n```",
        phrase('kit.same-questions'),
        |%kit<gaps>.map({ "- $_" }).join("\n"),
        "## {phrase('kit.whose')}",
        whose-it-is(%kit),
        "[{phrase('kit.mark')}](%kit<url>)",
        phrase('kit.mark-is-yours'),
        "## {phrase('kit.same-copy')}",
        "```sh\nsrcpans release verify .\n```",
        phrase('kit.what-verified-means'),
        "## {phrase('kit.come-back')}",
        reasons-to-look-again(%kit).map({ "- $_" }).join("\n");
    @parts.join("\n\n") ~ "\n";
}

sub how-to-call(%kit --> Str) {
    my ($routine, $module) = %kit<routine>, "Recipe::{titled(%kit<name>)}";
    given %kit<language> {
        when 'raku'       { "use $module;      # exports $routine" }
        when 'perl'       { "use $module '$routine';" }
        when 'python'     { "from {%kit<name>.subst('-', '_', :g)} import $routine" }
        when 'javascript' { "import \{ $routine \} from \"./index.js\";" }
    }
}

#| Inside srcpans a contract turns bad input away first.  On its own, the
#| code trusts whoever calls it, and they should know.
sub what-it-expects(%kit --> Str) {
    my @each = %kit<inputs>.map({ "`{.<name>}` ({.<type>.subst('-', ' ', :g)})" });
    phrase('kit.expects', each => @each.join(', '));
}

sub whose-it-is(%kit --> Str) {
    my $theirs = %kit<origin> ?? phrase('kit.readme-theirs', symbol => %kit<origin><symbol>, authors => %kit<authors>.join(', '), licence => %kit<licence>, url => "{%kit<origin><repository>}/blob/{%kit<origin><commit>}/{%kit<origin><path>}") !! phrase('kit.readme-ours');
    "$theirs {phrase('kit.readme-papers')}";
}

sub reasons-to-look-again(%kit --> List) {
    (
        phrase('kit.news', url => %kit<url>),
        |(phrase('kit.elsewhere', languages => %kit<elsewhere>.join(', ')) if %kit<elsewhere>),
        phrase('kit.portable-tests'),
        phrase('kit.promise-kept', promise => %kit<promise><id>),
    );
}

# ---- What each language installs it by

sub package-file(%kit --> Hash) {
    given %kit<language> {
        when 'raku'       { %( 'META6.json'     => in-raku(%kit)       ) }
        when 'perl'       { %( 'Makefile.PL'    => in-perl(%kit)       ) }
        when 'python'     { %( 'pyproject.toml' => in-python(%kit)     ) }
        when 'javascript' { %( 'package.json'   => in-javascript(%kit) ) }
    }
}

sub about-it(%kit --> Str) { "{%kit<problem>} {phrase('kit.cooked', url => %kit<url>)}" }

sub in-raku(%kit --> Str) {
    my %provides = %kit<code>.keys.map({ .subst(/ ^ 'lib/' /, '').subst('.rakumod', '').subst('/', '::', :g) => $_ });
    pretty-json(%(
        name => "Recipe::{titled(%kit<name>)}", version => %kit<version>, raku => '6.d', description => about-it(%kit), license => licence-in-full(%kit),
        authors => %kit<authors>, :%provides, depends => [], test-depends => ['JSON::Fast'], support => %( homepage => %kit<url> ),
    )) ~ "\n";
}

sub in-perl(%kit --> Str) {
    my $licence = %( MIT => 'mit', 'Apache-2.0' => 'apache_2_0', 'Artistic-2.0' => 'artistic_2' ){%kit<licence>} // 'open_source';
    qq:to/PERL/;
    # {phrase('kit.cooked', url => %kit<url>)}
    # SPDX-License-Identifier: Apache-2.0
    use v5.36;
    use ExtUtils::MakeMaker;

    WriteMakefile(
        NAME             => 'Recipe::{titled(%kit<name>)}',
        VERSION          => '%kit<version>',
        ABSTRACT         => '{in-quotes(about-it(%kit))}',
        AUTHOR           => '{in-quotes(%kit<authors>.join(', '))}',
        LICENSE          => '$licence',
        MIN_PERL_VERSION => '5.036',
        META_MERGE       => \{ resources => \{ homepage => '%kit<url>' \} \},
    );
    PERL
}

sub in-quotes(Str $text --> Str) { $text.subst(/ <[\\']> /, { "\\$_" }, :g) }

#| A JSON string is a TOML one too.
sub in-python(%kit --> Str) {
    my &quoted = -> $text { pretty-json(~$text) };
    my $authors = %kit<authors>.map({ "\{ name = {quoted($_)} \}" }).join(', ');
    qq:to/TOML/;
    # {phrase('kit.cooked', url => %kit<url>)}
    # SPDX-License-Identifier: Apache-2.0
    [build-system]
    requires = ["setuptools>=61"]
    build-backend = "setuptools.build_meta"

    [project]
    name = {quoted(%kit<name>)}
    version = {quoted(%kit<version>)}
    description = {quoted(about-it(%kit))}
    readme = "README.md"
    requires-python = ">=3.9"
    license = \{ text = {quoted(licence-in-full(%kit))} \}
    authors = [$authors]
    dependencies = []

    [project.urls]
    Recipe = {quoted(%kit<url>)}

    [tool.setuptools]
    packages = [{quoted(%kit<name>.subst('-', '_', :g))}]
    TOML
}

sub in-javascript(%kit --> Str) {
    pretty-json(%(
        name => %kit<name>, version => %kit<version>, description => about-it(%kit), type => 'module', exports => './index.js',
        license => licence-in-full(%kit), homepage => %kit<url>, author => %kit<authors>.join(', '), scripts => %( test => 'node --test' ),
    )) ~ "\n";
}
