# Copyright Nige Ltd. Author: Nigel Hamilton.
# Who may say yes.  A person approves by signing a Git tag that carries the
# change's whole ID; Git checks the signature.  The list of people whose
# signature counts is kept outside the project, where the project, its
# tests and an agent working in it do not write.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Project;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Change::Authority;

my constant SAYS = 'srcpans change: ';
constant MAY-LEAVE is export = 'srcpans may leave: ';       # leave to publish is not leave to run

#| The file of allowed signers: SRCPANS_REVIEWERS, which protected CI sets,
#| or the one on this machine.
sub reviewers-file($project --> IO::Path) is export {
    my $file = (%*ENV<SRCPANS_REVIEWERS> // $*HOME.add('.config/srcpans/reviewers')).IO;
    if $file.e and $file.resolve.Str.starts-with($project.folder.Str ~ '/') {
        stop-with('AUTHORITY_INVALID', phrase('change.the-list-of-reviewers'));
    }
    $file;
}

sub tag-for(Str $id --> Str) is export { "srcpans/$id.substr(0, 16)" }

#| What a person types to say yes to exactly this.
sub how-to-approve(Str $id, Str :$says = SAYS, Str :$scope --> Str) is export { "git tag -s {tag-for($id)} -m '{$says}$id'{$scope ?? " -m '$scope'" !! ''}" }

#| The reviewer who approved exactly this change, or a stop that says how.  One
#| with a limited scope needs that signed for too.
sub approving-reviewer($project, Str $id, Str :$says = SAYS, Str :$scope --> Str) is export {
    my $file = reviewers-file($project);
    my $ask  = { action => 'approve', human_input => ['signature'], tag => tag-for($id), message => $says ~ $id, |(:$scope if $scope) };
    unless $file.f {
        stop-with('REVIEW_REQUIRED', phrase('change.nobody-is-named-as', :$file), next => $ask);
    }
    my %tag = git($project.folder, 'cat-file', 'tag', "refs/tags/{tag-for($id)}");
    stop-with('REVIEW_REQUIRED', phrase('change.this-exact-change-is-waiting'), next => $ask) if %tag<exit>;
    stop-with('REVIEW_REQUIRED', phrase('change.the-approval-is-for-something'), next => $ask) unless is-about(%tag<out>, $says ~ $id);
    stop-with('REVIEW_REQUIRED', phrase('baseline.scope-not-signed'), next => $ask) if $scope and not is-about(%tag<out>, $scope);

    my %checked = git($project.folder, '-c', 'gpg.ssh.program=ssh-keygen', '-c', "gpg.ssh.allowedSignersFile=$file", '-c', 'gpg.ssh.revocationFile=', 'verify-tag', "refs/tags/{tag-for($id)}");
    stop-with('REVIEW_REQUIRED', phrase('change.the-approval-is-not-signed'), next => $ask) if %checked<exit>;
    (%checked<err> ~ %checked<out>) ~~ / 'signature for ' (\S+) / ?? ~$0 !! 'a listed reviewer';
}

#| The tag must be signed with an SSH key and say it all on a line of its
#| own, before the signature.
sub is-about(Str $tag, Str $words-needed --> Bool) {
    my ($words, $signature) = $tag.split('-----BEGIN SSH SIGNATURE-----', 2);
    return False without $signature;
    so $words.lines.first($words-needed);
}
