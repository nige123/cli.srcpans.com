# Copyright Nige Ltd. Author: Nigel Hamilton.
# `srcpans update`: srcpans replaces its own file with the latest release's.
# The new file is fetched to beside the old, and takes its place only once it
# is the file released, runs here, and is newer.  Until then, and whenever
# anything fails, the old file is as it was.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Failure;
use SRCPANS::Provider::Worker;
use SRCPANS::Update::Release;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Update;

has $.release = SRCPANS::Update::Release.to-update-from;
has $.file;                              # srcpans' own file; none when it runs from its source
has Str $.version is required;           # the version of this srcpans

#| How it ended: 'updated', 'already-latest', or 'kept' when the release is no newer.
method run(--> Hash) {
    my $name     = self!file-to-fetch;
    my $released = $!release.checksum-of($name) || stop-with('SOURCE_UNAVAILABLE', phrase('update.cannot-reach', from => $!release.from));
    return self!ended('already-latest', $!version) if $released eq digest-of-file($!file);

    my $new = "$!file.new".IO;
    LEAVE { $new.unlink if $new.defined and $new.e }
    my $latest = self!proven($name, $new, $released);
    return self!ended('kept', $latest) unless Version.new($latest) > Version.new($!version);
    stop-with('TOOL_UNAVAILABLE', phrase('update.cannot-replace', file => ~$!file)) unless try rename($new, $!file);
    self!ended('updated', $latest);
}

#| The released file for this system, once nothing stands in the way.
method !file-to-fetch(--> Str) {
    stop-with('TOOL_UNAVAILABLE', phrase('update.runs-from-source')) without $!file;
    stop-with('TOOL_UNAVAILABLE', phrase('update.needs-curl')) without on-path('curl');
    stop-with('TOOL_UNAVAILABLE', phrase('update.cannot-write', folder => ~$!file.parent)) unless $!file.parent.w;
    $!release.file-for-this-system
        || stop-with('TOOL_UNAVAILABLE', phrase('update.no-file-for-system', system => $!release.this-system));
}

#| The version of the new file, once it is known to be the one released and
#| to run on this machine.
method !proven(Str $name, IO::Path $new, Str $released --> Str) {
    stop-with('SOURCE_UNAVAILABLE', phrase('update.cannot-fetch', :$name)) unless $!release.fetch($name, $new);
    stop-with('SOURCE_UNAVAILABLE', phrase('update.checksum-differs')) unless digest-of-file($new) eq $released;
    $new.chmod(0o755);
    my ($runs, $said) = answer-of(~$new, 'version', '--brief');
    stop-with('TOOL_UNAVAILABLE', phrase('update.does-not-run')) unless $runs and $said.words;
    $said.words.tail;
}

method !ended(Str $happened, Str $latest --> Hash) { %( :$happened, was => $!version, :$latest, file => ~$!file ) }

#| srcpans' own file, behind any link to it.  None when raku runs it from its
#| source: then the program and what runs it are two files.
sub own-file() is export {
    return IO::Path unless $*EXECUTABLE.IO.resolve.Str eq $*PROGRAM.IO.resolve.Str;
    return '/proc/self/exe'.IO.resolve if '/proc/self/exe'.IO.e;
    my $called = ~$*EXECUTABLE;
    return $called.IO.resolve if $called.contains('/');
    my $found = on-path($called);
    $found ?? $found.IO.resolve !! IO::Path;
}
