# Copyright Nige Ltd. Author: Nigel Hamilton.
# INVARIANT respect-authors.srcpans.com lives here in code.
# The essential part of somebody's public software: one file's functions, at
# one commit, under a licence read word for word from that same commit.
use v6.d;
use SRCPANS::Change::Origin;
use SRCPANS::Document;
use SRCPANS::Failure;
use SRCPANS::Port::Wording;
use SRCPANS::Provider::Worker;
use SRCPANS::Rights;
use SRCPANS::Settings;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Port::Source;

#| What a file says of itself outranks the LICENSE beside it.
my constant OTHER-TERMS = rx:i/ 'SPDX-License-Identifier:' \h* (<[\w.+-]>+) | (<|w> [L|A]? 'GPL' | 'General Public License' | 'Mozilla Public' | 'All rights reserved' \W+ 'do not') /;

#| Which language a file is in, by its ending.
my constant %LANGUAGES = %(
    py => 'python', pl => 'perl', pm => 'perl', js => 'javascript', mjs => 'javascript', ts => 'typescript',
    rb => 'ruby',   go => 'go',   rs => 'rust', php => 'php',       lua => 'lua',        jl => 'julia',
);

#| Everything a port needs to know of where it came from.
sub essential-part(Str $said, %policy, Bool :$offline --> Hash) is export {
    my ($place, @symbols) = the-parts-named($said);
    stop-with('SOURCE_UNAVAILABLE', phrase('origin.offline')) if $offline;
    my %origin   = origin-named("{at-one-commit($place)}#@symbols[0]");
    my %licence  = licence-there(%origin);
    check-refusals(%policy);

    my $whole = text-at(%origin, %origin<path>) // stop-with('SOURCE_UNAVAILABLE', phrase('origin.no-such-file', path => %origin<path>));
    check-own-terms($whole, %licence<licence>, %origin<path>);
    my @parts = @symbols.map({ part-called($whole, $_) }).sort(*<lines>[0]);
    my $text  = (|needed-first($whole, %origin<path>), |@parts.map(*<text>)).join("\n");
    %(
        schema     => 'srcpans.origin/1',
        repository => %origin<repository>, commit => %origin<commit>, path => %origin<path>,
        language   => language-of(%origin<path>),
        parts      => @parts.map({ %( symbol => .<symbol>, lines => .<lines> ) }).Array,
        digest     => digest-of-text($text), :$text, |%licence,
    );
}

#| OWNER/REPO@COMMIT:PATH#ONE,TWO, or the address GitHub shows for a file.
sub the-parts-named(Str $said --> List) is export {
    my ($place, $symbols) = $said.split('#', 2);
    my @symbols = ($symbols // '').split(',').map(*.trim).grep(*.chars).unique;
    stop-with('INVALID_ARGUMENT', phrase('port.name-it-so')) unless @symbols;
    my $plain = $place.subst(/ ^ 'https://' /, '').subst(/ ^ 'github.com/' /, '')
        .subst(/ ^ (<-[/]>+ '/' <-[/]>+) '/blob/' (<-[/]>+) '/' /, { "$0\@$1:" });
    ($plain, |@symbols);
}

#| A tag or a branch can move, so what it means now is what is written down.
sub at-one-commit(Str $place --> Str) {
    my $parts = $place ~~ / ^ (<[\w.-]>+ '/' <[\w.-]>+) '@' (<[\w./+-]>+) ':' (.+) $ / or stop-with('INVALID_ARGUMENT', phrase('port.name-it-so'));
    return $place if $parts[1] ~~ / ^ <[0..9 a..f]> ** 40 $ /;
    stop-with('INVALID_ARGUMENT', phrase('port.name-it-so')) if $parts[1].starts-with('-');
    my %ended = run-bounded(['git', 'ls-remote', '--', "https://github.com/$parts[0]", ~$parts[1], "$parts[1]^\{\}"], '', seconds => 60);
    my $commit = commit-in(%ended<out>) // stop-with('SOURCE_UNAVAILABLE', phrase('port.no-such-version', version => ~$parts[1], repository => ~$parts[0]));
    "$parts[0]\@$commit:$parts[2]";
}

#| Git names a tag and then, marked ^{}, the commit it stands for.
sub commit-in(Str $said) is export {
    my @lines = $said.lines.grep(/ ^ <[0..9 a..f]> ** 40 \s /);
    my $line  = @lines.first(*.ends-with('^{}')) // @lines[0] // return Nil;
    $line.substr(0, 40);
}

sub licence-there(%origin --> Hash) {
    my ($file, $text) = LICENCE-FILES.map({ ($_, text-at(%origin, $_)) }).first(*[1].defined) // ();
    stop-with('RIGHTS_UNCLEARED', phrase('port.no-licence', repository => %origin<repository>), action => 'adapt') without $text;
    my $licence = licence-worded($text) // '';
    stop-with('RIGHTS_UNCLEARED', phrase('port.not-word-for-word', :$file, repository => %origin<repository>), action => 'adapt') unless permissive-choice($licence).defined;
    my $notice = text-at(%origin, 'NOTICE') // '';
    %(
        :$licence, licence_url => "%origin<repository>/blob/%origin<commit>/$file",
        notice  => "{$text.trim}\n" ~ ($notice.trim ?? "\n{$notice.trim}\n" !! ''),
        authors => whose($text) || [%origin<repository>.split('/')[*-2]],
    );
}

#| The names on the copyright lines, without the marks and the years.
sub whose(Str $text --> Array) is export {
    $text.lines.grep(&says-whose)
        .map({ .subst(/:i 'all rights reserved' .* /, '').subst(/:i 'copyright' | '(c)' | '©' | <[0..9]> ** 4 | 'present' | '<' <-[>]>* '>' /, '', :g).subst(/ ^ <[\W]>+ /, '').trim.subst(/ <[,.\s]>+ $ /, '') })
        .grep(*.chars).unique.head(5).Array;
}

sub check-refusals(%policy) {
    my $refused = (<inspect adapt> (&) (%policy<refuse> // []).list).keys.sort[0] // return;
    stop-with('RIGHTS_UNCLEARED', phrase('checks.this-project-refuses-it'), action => $refused);
}

sub check-own-terms(Str $whole, Str $licence, Str $path) {
    my $found = $whole.match(OTHER-TERMS) // return;
    return if ~$found[0] eq $licence;
    stop-with('RIGHTS_UNCLEARED', phrase('port.file-says-otherwise', :$path, terms => ~$found[0], :$licence), action => 'adapt');
}

sub part-called(Str $whole, Str $symbol --> Hash) {
    my ($first, $last) = the-function($whole.lines, $symbol);
    %( :$symbol, lines => [$first + 1, $last + 1], text => $whole.lines[$first .. $last].join("\n") ~ "\n" );
}

#| Python says at the top of a file what its functions use.
sub needed-first(Str $whole, Str $path --> List) {
    return () unless language-of($path) eq 'python';
    my @needed = $whole.lines.grep(/ ^ ['import ' | 'from ' <-[.\s]> \S* ' import '] <-[(\\]>+ $ /);
    @needed ?? (@needed.join("\n") ~ "\n",) !! ();
}

sub language-of(Str $path --> Str) is export { %LANGUAGES{$path.IO.extension.lc} // 'another language' }
