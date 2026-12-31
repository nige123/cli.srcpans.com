# Copyright Nige Ltd. Author: Nigel Hamilton.
# The project that is adopting something: its manifest, its lock, its linked
# tests, and an exact picture of all of them to compare against later.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Provider::Worker;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Project;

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

#| The tests that name a promise in iz4's own way: # INVARIANT its.name
method tests-naming(Str $promise --> List) {
    self!test-files.grep({ (try .slurp andthen .lines.first({ $_ ~~ / 'INVARIANT' \s+ (\S+) / and ~$0 eq $promise })).defined })
        .map(*.relative($!folder)).sort.List;
}

method !test-files(--> List) {
    self.files.grep(/ ^ [ t | xt | test | tests ] '/' /).map({ $!folder.add($_) }).List;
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
method picture(Str :$promise! --> Hash) {
    %(
        head     => self.head,
        lock     => digest-if-there($.lock-file),
        manifest => digest-if-there($.manifest-file),
        intent   => digest-if-there($!folder.add('IZ4')),
        tests    => self.tests-naming($promise).map({ $_ => digest-of-file($!folder.add($_)) }).hash,
    );
}

sub digest-if-there(IO::Path $file --> Str) { $file.f ?? digest-of-file($file) !! 'absent' }

#| Git with fixed arguments and none of the project's own Git programs.
sub git(IO::Path $folder, *@words --> Hash) is export {
    run-bounded(['git', '-c', 'core.hooksPath=/dev/null', '-c', 'core.fsmonitor=false', |@words.flat], '', seconds => 60, cwd => $folder);
}

#| A name for this project that says nothing about it to anyone else.
method key(--> Str) { digest-of-text($!folder.Str).substr(0, 16) }
