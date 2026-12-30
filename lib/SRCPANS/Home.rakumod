# Copyright Nige Ltd. Author: Nigel Hamilton.
# Where srcpans keeps what belongs to this machine and never to a project
# or the public: plans, trials, changes and upstream releases.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Home;

sub srcpans-home(--> IO::Path) is export {
    (%*ENV<SRCPANS_HOME> // $*HOME.add('.local/share/srcpans')).IO;
}

#| A folder of our own, readable by nobody else.
sub private-folder(Str $name --> IO::Path) is export {
    my $folder = srcpans-home.add($name);
    $folder.mkdir;
    .chmod(0o700) for srcpans-home, $folder;
    $folder;
}

#| The kept, unpacked release, if every file is still as it was published.
sub kept-artefact(%artefact --> IO::Path) is export {
    my $folder = srcpans-home.add('artefacts').add(%artefact<sha256>);
    unless $folder.add('files').d {
        stop-with('ARTEFACT_MISSING', phrase('provider.is-not-kept', file => %artefact<file>), file => %artefact<file>);
    }
    unless tree-digest($folder.add('files')) eq %artefact<tree_sha256> {
        stop-with('PROVIDER_CHANGED', phrase('provider.the-kept-copy', file => %artefact<file>, :$folder));
    }
    $folder.add('files');
}

#| One digest for a folder: every file's path and bytes, in order.
sub tree-digest(IO::Path $folder --> Str) is export {
    digest-of-text(files-under($folder).map({ .relative($folder) ~ "\0" ~ digest-of-file($_) }).sort.join("\n"));
}

sub files-under(IO::Path $folder --> List) is export {
    $folder.dir.map({ .d ?? |files-under($_) !! $_ }).List;
}
