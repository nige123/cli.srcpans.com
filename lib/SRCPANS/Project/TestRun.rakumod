# Copyright Nige Ltd. Author: Nigel Hamilton.
# One linked test, run once on its own and shut in as iz4's gate is, with
# everything it said kept.  iz4 keeps a few lines, which cannot show that two
# failures are the same one.  This reads no language: a test is a program that
# exits, and what it prints is compared as text.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Document;
use SRCPANS::Project;
use SRCPANS::Project::Intent;
use SRCPANS::Provider::Worker;

unit module SRCPANS::Project::TestRun;

#| How the test ended.  `known` is False where it could not be run to an end
#| here, and then nothing may be concluded from it.
sub run-alone(IO::Path $tree, Str $file --> Hash) is export {
    my @program = program-for-test($tree, $file);
    return %( :!known ) unless @program;

    my %ended = run-bounded([|around-the-gate($tree), |@program], '', seconds => patience($tree), cwd => $tree, env => gate-environment($tree));
    return %( :!known ) if %ended<timed-out> or %ended<flooded>;
    my @said = plainly(%ended<out>, $tree), plainly(%ended<err>, $tree);
    %(
        :known,
        exit     => %ended<exit>,
        passed   => %ended<exit> == 0,
        failures => named-failures(@said.join("\n")).Array,
        words    => why-it-failed(@said).Array,
        output   => digest-of-text(@said.join("\n--\n")),
    );
}

#| The project's own way to run a test, as iz4 was told it; else the way iz4
#| runs a file of that language.  None is an answer too: the test is not run.
sub program-for-test(IO::Path $tree, Str $file --> List) {
    my $own = git($tree, <config --get iz4.checkCmd>)<out>.trim;
    return $own.subst('{file}', $file, :g).words.List if $own;
    given own-language($tree.add($file)) || language-of-tests($tree) {
        when 'raku'   { ('raku', '-I', 'lib', $file) }
        when 'perl'   { ('perl', '-Ilib', |('-Ilocal/lib/perl5' if $tree.add('local/lib/perl5').d), $file) }
        when 'python' { ('python3', '-m', 'pytest', '-q', $file) }
        when 'ruby'   { ('ruby', '-Ilib', '-Itest', $file) }
        when 'go'     { ('go', 'test', './' ~ $file.IO.parent.Str) }
        when 'sh'     { ('sh', $file) }
        default       { () }
    }
}

my constant %BY-EXTENSION = %( rakutest => 'raku', t => 'perl', py => 'python', rb => 'ruby', go => 'go', rs => 'rust', ts => 'typescript', tsx => 'typescript', js => 'javascript', mjs => 'javascript' );

#| What iz4 takes a file to be from its name; '' where the name does not say.
sub own-language(IO::Path $file --> Str) {
    my $ending = $file.extension;
    return 'raku' if $ending eq 't' and is-in-raku($file.slurp(:enc<latin-1>));
    %BY-EXTENSION{$ending} // '';
}

sub is-in-raku(Str $text --> Bool) {
    return True if $text.contains('use v6');
    $text.contains('use Test;') and not $text.contains('Test::More');
}

#| What most of the project's tests are in, which is how iz4 runs the rest.  Were
#| this to differ from iz4's own choice, the two would not agree on the
#| failure, and it would be excused from nothing.
sub language-of-tests(IO::Path $tree --> Str) {
    my %count = bag <t test tests spec specs __tests__ features>.map({ $tree.add($_) }).grep(*.d).map({ |.dir }).grep(*.f).map(&own-language).grep(*.chars);
    %count ?? %count.max(*.value).key !! 'sh';
}

#| What was said, without what differs between two runs of the same thing:
#| colour, where the copy is, times, and names made up for one run.
sub plainly(Str $said, IO::Path $tree --> Str) is export {
    $said.subst(/ \x[1b] '[' <[0..9 ;]>* <[a..z A..Z]> /, '', :g)
         .subst($tree.Str, 'PROJECT', :g)
         .subst(/ '/tmp/' <-[\s ' " ) , : ’ ]>+ /, '/tmp/MADE-UP', :g)
         .subst(/ \d ** 4 '-' \d\d '-' \d\d <[T \s]> \d\d ':' \d\d [':' \d\d ['.' \d+]?]? 'Z'? /, 'WHEN', :g)
         .subst(/ « \d+ ['.' \d+]? \s? [ 'ms' | 's' | 'sec' | 'seconds' | 'wallclock' ] » /, 'A-WHILE', :g)
         .subst(/ « <[0..9 a..f]> ** 12..* » /, 'MADE-UP', :g)
         .trim;
}

#| The checks inside a test that failed, by name, where it speaks TAP.
sub named-failures(Str $said --> List) {
    $said.lines.grep(/ ^ \h* 'not ok' » /).grep({ not .contains('# TODO') }).map({ .trim.subst(/ ^ 'not ok' \h* \d* \h* '-'? \h* /, '') }).List;
}

#| A few lines for a person: the failures themselves, and what was said of them.
sub why-it-failed(@said --> List) {
    my @lines = @said.reverse.map(*.lines).flat.map(*.trim).grep(*.chars);
    my @telling = @lines.grep({ not .starts-with('ok ') });
    (@telling || @lines).head(REASON-LINES).map(*.substr(0, REASON-LENGTH)).List;
}
