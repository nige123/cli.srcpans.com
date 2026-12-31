# Copyright Nige Ltd. Author: Nigel Hamilton.
# Tells the coding agents that work in a repository to check srcpans first.
# It keeps one marked part of the files they read; the rest is never touched.
use v6.d;
use JSON::Fast;
use SRCPANS::Document;
use SRCPANS::Failure;
use SRCPANS::Words;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Project::Agents;

my constant OUR-START = '<!-- srcpans: start. srcpans init keeps this part current; everything else is yours. -->';
my constant OUR-END   = '<!-- srcpans: end -->';

#| Install or refresh the instructions.  Gives back the files that changed.
sub install-for-agents(IO::Path $folder --> List) is export {
    my %wanted = 'AGENTS.md' => instructions();
    %wanted<CLAUDE.md> = claude-needs($folder);
    my %texts = %wanted.keys.grep({ %wanted{$_} }).map({ $_ => with-our-part($folder.add($_), %wanted{$_}) });

    my @changed = %texts.keys.grep({ %texts{$_} ne text-of($folder.add($_)) }).sort;
    my $servers = with-our-server(text-of($folder.add('.mcp.json')));
    write-whole(real-file($folder, $_), %texts{$_}) for @changed;
    return @changed.List if $servers eq text-of($folder.add('.mcp.json'));
    write-whole(real-file($folder, '.mcp.json'), $servers);
    (|@changed, '.mcp.json').List;
}

#| Where agents look for the tools of a project.  Ours is put in as text, so
#| the owner's own entries keep their order and their spacing; an entry
#| called srcpans that is there already is left as it is.
sub with-our-server(Str $text --> Str) {
    my $ours = '"srcpans": { "command": "srcpans", "args": ["mcp"] }';
    return "\{\n  \"mcpServers\": \{\n    $ours\n  \}\n\}\n" unless $text.trim;

    my $is = try from-json($text);
    stop-with('INVALID_DOCUMENT', phrase('project.mcp-is-not-json')) unless $is ~~ Associative;
    return $text if $is<mcpServers><srcpans>:exists;
    my $with = $is<mcpServers>:exists
        ?? $text.subst(/ '"mcpServers"' \s* ':' \s* '{' /, { "$_\n    $ours" ~ ($is<mcpServers>.elems ?? ',' !! '') })
        !! $text.subst('{', "\{\n  \"mcpServers\": \{\n    $ours\n  \}" ~ ($is.elems ?? ',' !! ''));
    my $now = try from-json($with);
    stop-with('INVALID_DOCUMENT', phrase('project.mcp-is-not-json')) unless $now and $now<mcpServers><srcpans>:exists;
    $with;
}

#| Claude Code reads CLAUDE.md, which can hand it AGENTS.md whole.
sub claude-needs(IO::Path $folder --> Str) {
    my $claude = $folder.add('CLAUDE.md');
    return '@AGENTS.md' unless $claude.e;
    return '' if $claude.resolve eq $folder.add('AGENTS.md').resolve;      # one is a link to the other
    outside-our-part($claude.slurp).lines.first(*.trim eq '@AGENTS.md') ?? '' !! '@AGENTS.md';
}

sub with-our-part(IO::Path $file, Str $words --> Str) {
    my $text = text-of($file);
    my $part = "{OUR-START}\n$words\n{OUR-END}\n";
    check-marks($text, $file.basename);
    return $text.subst(OUR-START ~ $text.split(OUR-START, 2)[1].split(OUR-END, 2)[0] ~ OUR-END ~ "\n", $part) if $text.contains(OUR-START);
    return $part unless $text.trim;
    $text.trim-trailing ~ "\n\n" ~ $part;
}

sub outside-our-part(Str $text --> Str) {
    return $text unless $text.contains(OUR-START & OUR-END);
    $text.split(OUR-START, 2)[0] ~ $text.split(OUR-END, 2)[1];
}

#| Half a pair of marks means somebody edited them, and only they know what
#| belongs to whom.
sub check-marks(Str $text, Str $name) {
    my ($starts, $ends) = $text.comb(OUR-START).elems, $text.comb(OUR-END).elems;
    return if $starts == $ends and $starts <= 1 and ($text.index(OUR-START) // 0) <= ($text.index(OUR-END) // 0);
    stop-with('INVALID_DOCUMENT', phrase('project.the-srcpans-marks', :$name));
}

sub text-of(IO::Path $file --> Str) { $file.f ?? $file.slurp !! '' }

#| Follow a link to the file itself, but never out of the project.
sub real-file(IO::Path $folder, Str $name --> IO::Path) {
    my $file = $folder.add($name);
    return $file unless $file.l;
    my $real = $file.resolve;
    stop-with('INVALID_DOCUMENT', phrase('project.is-a-link', :$name)) unless $real.Str.starts-with($folder.resolve.Str ~ '/');
    $real;
}

#| What the marked part of AGENTS.md says.
sub instructions(--> Str) is export {
    qq:to/WORDS/.trim-trailing;
    ## Check srcpans first

    {CHECK-FIRST}

    - Look: use the srcpans tool `solve`, or `srcpans solve "what the code should do" --for LANGUAGE --json`. One small answer has the code, its licence, its checks and its gaps. It sends nothing from this machine.
    - Report: pass on the answer's `tell` line. It holds only what was counted. Never guess at time or money saved.
    - Use: when the answer's `adds` is empty, the code comes with the language and adds nothing, so use it without asking. When it names software, ask first.
    - Propose: `srcpans plan` changes nothing. Each answer's `next` says what comes after it.
    - Say which software would be used, who wrote it, its licence, and which of our promises it affects.
    - Watch: if there is a `srcpans.lock`, use the tool `alerts`, or `srcpans alerts --json`, once at the start of a session. Tell the person about a known flaw or a new version; say nothing when all is clear.
    - A person decides. Never approve a change, establish a promise or sign for anybody. `srcpans accept` works only after they have.
    - Without the command, read https://srcpans.com/api or say that srcpans could not be checked.
    WORDS
}
