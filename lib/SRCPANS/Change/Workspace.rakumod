# Copyright Nige Ltd. Author: Nigel Hamilton.
# The place a candidate is tried: a copy of the project, outside it, with
# the proposed lock staged on top.  The project itself is never touched.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Project;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Change::Workspace;

has IO::Path $.folder is required;
has SRCPANS::Project $.project is required;

method for-operation($project, Str $name) {
    stop-with('INVALID_ARGUMENT', phrase('change.is-not-a-name-srcpans', :$name)) unless $name ~~ / ^ <[a..z]> <[a..z 0..9 -]>* $ /;
    my $folder = private-folder('work').add($project.key).add($name);
    self.new(:$folder, :$project);
}

#| Where the project is looked at as it is, with no operation in mind.  No
#| operation can have this name.
method for-the-project($project) { self.new(folder => private-folder('work').add($project.key).add('.baseline'), :$project) }

method tree(--> IO::Path)   { $!folder.add('tree') }
method before(--> IO::Path) { $!folder.add('before') }

#| Start again from the project as it is, with these files on top.
method lay-out(%files) {
    self!copy-the-project($.tree, $!project.files);
    for %files.kv -> $name, $text { write-whole($.tree.add($name), $text) }
    git-or-stop($.tree, <add -A -f --> , %files.keys.sort.List);
}

#| The project without the candidate: what fails here fails whatever the
#| candidate does.
method lay-out-before(--> IO::Path) {
    self!copy-the-project($.before, $!project.files);
    $.before;
}

method !copy-the-project(IO::Path $tree, @names) {
    remove-folder($tree) if $tree.d;
    $tree.mkdir;
    for @names -> $name {
        my $copy = $tree.add($name);
        $copy.parent.mkdir;
        my $ours = $!project.folder.add($name);
        $ours.copy($copy);
        $copy.chmod(0o755) if $ours.x;      # Raku++ copies the words alone, and a program must still run
    }
    git-or-stop($tree, <init -q>);
    self!run-tests-as-the-project-does($tree);
    commit($tree, phrase('change.the-project-as-it-is'));
}

#| How this project's tests are run, and for how long, is a setting of its clone, and a copy
#| of the files does not bring it.  Without it the wrong program runs them.
method !run-tests-as-the-project-does(IO::Path $tree) {
    for <iz4.checkCmd iz4.jobs srcpans.testSeconds> -> $setting {
        my $said = git($!project.folder, 'config', '--get', $setting)<out>.trim;
        git-or-stop($tree, 'config', $setting, $said) if $said;
    }
}

#| Exactly what would change, as a person would review it.
method patch(--> Str) { git($.tree, <diff --staged --no-color --no-ext-diff>)<out> }

#| What is staged and what is in the folder must be the same thing.
method is-as-staged(--> Bool) { git($.tree, <diff --quiet --no-ext-diff>)<exit> == 0 }

method keep(Str $name, %document) { write-json($!folder.add("$name.json"), %document); %document }

method kept(Str $name) {
    my $file = $!folder.add("$name.json");
    $file.f ?? read-json-file($file) !! Nil;
}

method forget(*@names) { for @names { my $file = $!folder.add("$_.json"); $file.unlink if $file.f } }

sub commit(IO::Path $tree, Str $words) {
    git-or-stop($tree, <add -A -f>);
    git-or-stop(
        $tree,
        <-c user.name=srcpans -c user.email=trial@srcpans.invalid -c commit.gpgsign=false commit -q --allow-empty --no-verify -m>,
        $words,
    );
}

sub git-or-stop(IO::Path $tree, *@words) {
    my %ended = git($tree, @words);
    stop-with('INTERNAL_ERROR', phrase('change.the-candidate', why => (%ended<err>.lines.head // 'git stopped'))) if %ended<exit>;
}

#| Only ever a folder srcpans made, under its own home.
sub remove-folder(IO::Path $folder) {
    stop-with('INTERNAL_ERROR', phrase('change.is-not-ours-to-remove', :$folder)) unless $folder.Str.starts-with(srcpans-home.add('work').Str);
    for $folder.dir { .d && !.l ?? remove-folder($_) !! .unlink }
    $folder.rmdir;
}
