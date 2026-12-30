# Copyright Nige Ltd. Author: Nigel Hamilton.
# Who may say yes.  A person approves by signing a Git tag that carries the
# change's whole ID; Git checks the signature.  The list of people whose
# signature counts is kept outside the project, where the project, its
# tests and an agent working in it do not write.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Project;

unit module SRCPANS::Change::Authority;

my constant SAYS = 'srcpans change: ';

#| The file of allowed signers: SRCPANS_REVIEWERS, which protected CI sets,
#| or the one on this machine.
sub reviewers-file($project --> IO::Path) is export {
    my $file = (%*ENV<SRCPANS_REVIEWERS> // $*HOME.add('.config/srcpans/reviewers')).IO;
    if $file.e and $file.resolve.Str.starts-with($project.folder.Str ~ '/') {
        stop-with('AUTHORITY_INVALID', 'The list of reviewers is inside the project, where the change itself could edit it. Keep it outside.');
    }
    $file;
}

sub tag-for(Str $id --> Str) is export { "srcpans/$id.substr(0, 16)" }

#| What a person types to say yes to exactly this.
sub how-to-approve(Str $id --> Str) is export { "git tag -s {tag-for($id)} -m '{SAYS}$id'" }

#| The reviewer who approved exactly this change, or a stop that says how.
sub approving-reviewer($project, Str $id --> Str) is export {
    my $file = reviewers-file($project);
    my $ask  = { action => 'approve', human_input => ['signature'], tag => tag-for($id), message => SAYS ~ $id };
    unless $file.f {
        stop-with('REVIEW_REQUIRED', "Nobody is named as a reviewer yet. A person lists who may approve in $file.", next => $ask);
    }
    my %tag = git($project.folder, 'cat-file', 'tag', "refs/tags/{tag-for($id)}");
    stop-with('REVIEW_REQUIRED', 'This exact change is waiting for a person to approve it.', next => $ask) if %tag<exit>;
    stop-with('REVIEW_REQUIRED', 'The approval is for something else.', next => $ask) unless is-about(%tag<out>, $id);

    my %checked = git($project.folder, '-c', 'gpg.ssh.program=ssh-keygen', '-c', "gpg.ssh.allowedSignersFile=$file", '-c', 'gpg.ssh.revocationFile=', 'verify-tag', "refs/tags/{tag-for($id)}");
    stop-with('REVIEW_REQUIRED', 'The approval is not signed by anyone allowed to give it.', next => $ask) if %checked<exit>;
    (%checked<err> ~ %checked<out>) ~~ / 'signature for ' (\S+) / ?? ~$0 !! 'a listed reviewer';
}

#| The tag must be signed with an SSH key and say the whole ID on a line of
#| its own, before the signature.
sub is-about(Str $tag, Str $id --> Bool) {
    my ($words, $signature) = $tag.split('-----BEGIN SSH SIGNATURE-----', 2);
    return False without $signature;
    so $words.lines.first(SAYS ~ $id);
}
