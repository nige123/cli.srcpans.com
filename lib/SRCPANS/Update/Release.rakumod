# Copyright Nige Ltd. Author: Nigel Hamilton.
# srcpans' latest release: which of its files is for this system, the sha256
# it gives for one, and the fetching of it.
use v6.d;
use SRCPANS::Settings;

unit class SRCPANS::Update::Release;

#| Where its files are: a URL with no / at its end.
has Str $.from = RELEASES-URL;

#| The release SRCPANS_UPDATE_FROM names, a mirror or a folder, or srcpans' own.
method to-update-from() {
    my $named = (%*ENV<SRCPANS_UPDATE_FROM> // '').trim;
    $named ?? self.new(from => $named) !! self.new;
}

#| This system, as it names itself: Linux x86_64, Darwin arm64.
method this-system(--> Str) { <-s -m>.map({ answer-of('uname', $_)[1].trim }).join(' ') }

#| The file released for this system; '' when there is none.
method file-for-this-system(--> Str) { %RELEASED-FILES{self.this-system} // '' }

#| The sha256 the release gives for a file; '' when it cannot be read.
method checksum-of(Str $name --> Str) {
    my ($worked, $said) = answer-of(|self!fetching("$name.sha256"));
    $worked ?? ($said.words[0] // '').lc !! '';
}

#| True when all of the file is at the place asked for.
method fetch(Str $name, IO::Path $to --> Bool) { answer-of(|self!fetching($name), '--output', $to.Str)[0] }

method !fetching(Str $name --> List) {
    (
        'curl', '--fail', '--silent', '--show-error', '--location',
        '--connect-timeout', FETCH-CONNECT-SECONDS.Str,
        '--max-time', FETCH-SECONDS.Str,
        "$!from/$name",
    )
}

#| Whether a program worked, and what it said.
sub answer-of(*@command --> List) is export {
    CATCH { default { return (False, '') } }
    my $ran  = run |@command, :out, :err;
    my $said = $ran.out.slurp(:close);
    $ran.err.slurp(:close);
    return ($ran.exitcode == 0, $said);
}
