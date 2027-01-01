# Copyright Nige Ltd. Author: Nigel Hamilton.
# The project that is adopting something: its manifest, its lock, its linked
# tests, and an exact picture of all of them to compare against later.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Provider::Worker;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Project;

my constant NOT-A-TEST = <md markdown txt rst adoc org html htm pdf json yml yaml toml csv svg png jpg jpeg gif css>;     # as iz4 has it

has IO::Path $.folder is required;

method at(IO() $folder) {
    stop-with('INVALID_ARGUMENT', phrase('project.there-is-no-folder-at', :$folder)) unless $folder.d;
    self.new(folder => $folder.resolve);
}

method lock-file(--> IO::Path)     { $!folder.add('srcpans.lock') }
method manifest-file(--> IO::Path) { $!folder.add('srcpans.json') }

method lock(--> Hash) {
    $.lock-file.f ?? read-json-file($.lock-file) !! { schema => 'srcpans.lock/1', bindings => {} };
}

method manifest(--> Hash) {
    $.manifest-file.f ?? read-json-file($.manifest-file) !! { schema => 'srcpans.manifest/1', operations => {} };
}

method binding(Str $name) { self.lock<bindings>{$name} }

#| Everything in use, by name, with the language it was adopted for.  The
#| lock says what runs; the manifest says what it was asked for.
method uses(--> Hash) {
    my %asked = self.manifest<operations> // {};
    self.lock<bindings>.map({ .key => %( |.value, target => (%asked{.key}<for> // 'raku') ) }).hash;
}

method policy(--> Hash)   { (self.manifest<policy> // {}).hash }

#| The tests that name a promise.  iz4 takes its whole name anywhere in a test,
#| a heading or a sentence, and so do we: these are the tests iz4 will run.
method tests-naming(Str $promise --> List) {
    self!test-files.grep({ names-whole((try .slurp) // '', $promise) }).map(*.relative($!folder)).sort.List;
}

#| The name itself, and not a part of a longer one.  A full stop after it ends
#| a sentence.
sub names-whole(Str $text, Str $name --> Bool) is export {
    so $text ~~ / <!after <[A..Z a..z 0..9 . \-]>> $name <!before <[A..Z a..z 0..9 \-]> | '.' <[A..Z a..z 0..9]>> /;
}

method !test-files(--> List) {
    self.files.grep(/ ^ [ t | xt | test | tests ] '/' /).map({ $!folder.add($_) }).grep({ .extension.lc ne any(NOT-A-TEST) }).List;
}

#| Every file Git tracks or would track here, by its path in the project.
method files(--> List) {
    my %listed = git($!folder, <ls-files -co --exclude-standard -z>);
    stop-with('INVALID_ARGUMENT', phrase('project.is-not-a-git-repository', :$!folder)) if %listed<exit>;
    %listed<out>.split("\0", :skip-empty).grep({ $!folder.add($_).f }).unique.sort.List;
}

method head(--> Str) {
    my %head = git($!folder, <rev-parse --verify -q HEAD>);
    %head<exit> ?? 'unborn' !! %head<out>.trim;
}

#| What a decision was made against.  Any difference makes it out of date.
#| Where no promise of the project's own is named, all of its tests count.
method picture(%promise --> Hash) {
    my @tests = rests-on-recipe(%promise) ?? self!test-files.map(*.relative($!folder)) !! self.tests-naming(%promise<consumer>);
    %(
        head     => self.head,
        lock     => digest-if-there($.lock-file),
        manifest => digest-if-there($.manifest-file),
        intent   => digest-if-there($!folder.add('IZ4')),
        tests    => @tests.map({ $_ => digest-of-file($!folder.add($_)) }).hash,
    );
}

#| A small recipe may keep only its own promise, where a person chose that.
#| It is written in the lock, so it never passes for one of the project's.
sub rests-on-recipe(%promise --> Bool) is export { (%promise<rests_on> // '') eq 'recipe' }

sub digest-if-there(IO::Path $file --> Str) { $file.f ?? digest-of-file($file) !! 'absent' }

#| Git with fixed arguments and none of the project's own Git programs.
sub git(IO::Path $folder, *@words --> Hash) is export {
    run-bounded(['git', '-c', 'core.hooksPath=/dev/null', '-c', 'core.fsmonitor=false', |@words.flat], '', seconds => 60, cwd => $folder);
}

#| A name for this project that says nothing about it to anyone else.
method key(--> Str) { digest-of-text($!folder.Str).substr(0, 16) }
