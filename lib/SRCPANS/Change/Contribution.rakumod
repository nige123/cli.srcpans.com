# Copyright Nige Ltd. Author: Nigel Hamilton.
# INVARIANT private-stays-private.srcpans.com lives here in code.
# A copy of our own code for a public recipe, fit to give away.  It is made
# from what may be said, looked over for what may not, and counts as agreed
# only while it is exactly what a listed person signed.  Nothing sends it.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Project;
use SRCPANS::Project::Intent;
use SRCPANS::Registry::OwnWork;
use SRCPANS::Rights;
use SRCPANS::Change::Authority;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Change::Contribution;

my constant PAPER    = 'CONTRIBUTION.json';
my constant TOLD     = <recipe release title target contract requires dependencies>;      # what a public recipe says anyway
my constant TOO-SHORT = 4;                          # letters: a shorter name is found inside other words

#| What looks like a secret or a place inside an organisation.
my constant TELLTALE = (
    'a private key'           => rx/ '-----BEGIN ' <[A..Z\s]>* 'PRIVATE KEY' /,
    'a credential'            => rx/ 'AKIA' <[A..Z 0..9]> ** 16 | 'gh' <[pousr]> '_' \w ** 20 | 'sk_live_' | 'xox' <[abprs]> '-' | 'srcpans_' <[0..9 a..f]> ** 20 /,
    'a password'              => rx:i/ [password || passwd || secret || 'api' <[_-]>? key] \s* <[=:]>+ '>'? \s* <["']> /,
    'an email address'        => rx/ <[\w.+-]>+ '@' <[\w-]>+ '.' \w+ /,
    'a folder on a machine'   => rx/ '/' [home || Users || root] '/' | <[A..Z]> ':\\' /,
    'a machine inside'        => rx:i/ <[\w-]>+ '.' [internal || local || corp || lan || intranet] » | localhost /,
    'an address inside'       => rx/ « [10 || 127 || '192.168' || '172.' [1 <[6..9]> || 2\d || 3 <[01]>]] '.' \d+ '.' \d+ /,
);

#| The files of the copy, by name.  `module` gives the code a name that says
#| nothing about whose it was.
sub contribution($project, $catalogue, Str $name, %binding, Str :$module --> Hash) is export {
    check-permission('redistribute', %( |%binding<provider>, rights => %binding<rights> ), $project.policy);
    my %whole = own-release-paper($project, $catalogue, $name, %binding);
    stop-with('RIGHTS_UNCLEARED', phrase('contribution.whose-work')) if %whole<sources>.first(*<relation> eq 'uncertain');

    my %provider = %whole<provider>;
    my $called   = $module // %provider<module>;
    stop-with('INVALID_ARGUMENT', phrase('contribution.not-a-module', module => $called)) unless $called ~~ / ^ <[A..Z]> \w* ['::' \w+]* $ /;
    my $code     = %whole<files>.values[0].subst(/ « $(%provider<module>) » /, $called, :g);
    my $file     = "lib/{$called.subst('::', '/', :g)}.rakumod";
    my %paper    =
        schema   => 'srcpans.contribution/1',
        |(%whole{TOLD}:p),
        sources  => %whole<sources>,
        licence  => %whole<rights><licence>,
        provider => %( :$file, module => $called, routine => %provider<routine>, digest => digest-of-text($code) ),
        checks   => %( (%whole<evidence><passed failed suite>:p) ),
        renamed  => $called ne %provider<module>;

    check-nothing-shows($project, %binding, $code, %whole<rights><notice>);
    %( $file => $code, NOTICE => "%paper<licence>\n%whole<rights><licence_url>\n\n%whole<rights><notice>\n", PAPER, pretty-json(%paper) ~ "\n" );
}

#| Stop on the first look if anything in the code is about us.  Each is told
#| by its line; what it was is not repeated.
sub check-nothing-shows($project, %binding, Str $code, Str $notice) {
    my @ours   = names-of-ours($project, %binding);
    my $credit = set $notice.lines.map(*.trim).grep(*.chars);
    my @found  = $code.lines.kv.map(-> $at, $line {
        next if $line.subst(/ ^ \h* '#' \h* /, '').trim ∈ $credit;      # the author's own words stay
        |(what-shows($line, @ours).map({ %( line => $at + 1, what => $_ ) }))
    });
    return unless @found;
    stop-with('WOULD_DISCLOSE', phrase('contribution.would-show', what => @found.map({ "line {.<line>}, {.<what>}" }).join('; ')), found => @found.Array);
}

sub what-shows(Str $line, @ours --> List) is export {
    my $low = $line.lc;
    (|TELLTALE.grep(-> $sign { $line ~~ $sign.value }).map(*.key), |('a name of yours' if @ours.first({ $low.contains($_) }))).List;
}

#| What this project and its people are called, in small letters.
sub names-of-ours($project, %binding --> List) {
    my &setting = -> *@words { git($project.folder, |@words)<out>.trim };
    my @promise = rests-on-recipe(%binding<promise>) ?? () !! %binding<promise><consumer>.split('.');      # a recipe's is public
    my @labels  = @promise.skip.grep({ $_ ne any(<com org net example co uk io dev recipes srcpans>) });
    my @remote  = setting(<config --get remote.origin.url>).subst(/ '.git' $ /, '').split(/ <[/:@]> /).tail(2);
    (@promise.join('.'), |@labels, |@remote, $project.folder.basename, setting(<config user.name>), setting(<config user.email>))
        .map(*.lc).grep(*.chars >= TOO-SHORT).unique.List;
}

#| One name for exactly these files.
sub digest-of-files(%files --> Str) is export { digest-of(%files.map({ .key => digest-of-text(.value) }).Hash) }

#| A folder made before: what it is now, and who agreed that it may leave.
sub agreed-to-leave($project, IO::Path $folder --> Hash) is export {
    my $paper = $folder.add(PAPER);
    stop-with('INVALID_ARGUMENT', phrase('contribution.not-one', folder => $folder.basename)) unless $paper.f;
    my @there = files-given($folder);
    my %files = @there.map({ .relative($folder) => .slurp });
    my %said  = read-json-file($paper);
    my $file  = %said<provider><file> // '';
    my $is-whole = (%files.keys.sort.join("\n") eq (PAPER, 'NOTICE', $file).sort.join("\n") and digest-of-text(%files{$file}) eq %said<provider><digest>);
    stop-with('PROVIDER_CHANGED', phrase('contribution.changed')) unless $is-whole;

    my $id = digest-of-files(%files);
    %( id => $id, by => approving-reviewer($project, $id, says => MAY-LEAVE), recipe => %said<recipe>, files => %files.keys.sort.Array );
}

#| Every file, and no link that leads out of the folder.
sub files-given(IO::Path $folder --> List) {
    $folder.dir.sort.map(-> $each {
        stop-with('PROVIDER_CHANGED', phrase('contribution.changed')) if $each.l;
        |($each.d ?? files-given($each) !! $each)
    }).List;
}
