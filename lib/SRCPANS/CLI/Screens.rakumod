# Copyright Nige Ltd. Author: Nigel Hamilton.
# Each result as a person reads it: the title, where things stand, and the
# one thing to do next.  Plain words; Dress colours them.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::CLI::Dress;
use SRCPANS::CLI::Commands;
use SRCPANS::Change::Authority;

unit module SRCPANS::CLI::Screens;

sub screen-for(Str $command, %r --> List) is export {
    my @body = do given $command {
        when 'find'              { found(%r)     }
        when 'show'              { recipe(%r)    }
        when 'prompt'            { prompt(%r)    }
        when 'status'            { status(%r)    }
        when 'alerts'            { alerts(%r)    }
        when 'plan'              { plan(%r)      }
        when 'test'              { trial(%r)     }
        when 'review'            { review(%r)    }
        when 'prepare' | 'inhouse' | 'rollback' { prepared(%r) }
        when 'accept'            { accepted(%r)  }
        when 'version'           { (|logo-lines(), '', |simply(%r)) }
        default                  { simply(%r)    }
    };
    ("{BRAND} srcpans $command: {%r<message>}", '', |@body).List;
}

sub found(%r --> List) {
    return ('Try fewer or plainer words, or tell us what is missing: https://srcpans.com', '', 'next:  srcpans find "another way to say it"') unless %r<recipes>;
    my @shown = %r<recipes>.head(5);
    my @rows  = @shown.map(-> %f { [%f<recipe>, standing-of(%f), %f<title>] });
    my $more  = %r<recipes> - @shown;
    (
        |table(@rows), |("  and $more more with --json" if $more > 0), '',
        "found by {@shown[0]<why>.join(', ')}", |legend(@shown.map(*<pans>.Slip)), '',
        "next:  srcpans show {@shown[0]<slug>}{%r<target> ?? " --for {%r<target>}" !! ''}",
    ).List;
}

#| One language says its standing in words; all of them, as a row of marks.
sub standing-of(%f --> Str) {
    return "{%MARKS{%f<pans>[0]<standing>}} {%f<pans>[0]<words>}" if %f<pans> == 1;
    %f<pans>.map({ %MARKS{.<standing>} ~ ' ' ~ .<target> }).grep({ not .starts-with(%MARKS<none>) }).join('  ');
}

sub legend(@pans --> List) {
    my %words = native => 'native', bridged => 'through another language', 'needs-recheck' => 'needs recheck', none => 'no mix yet';
    (@pans.map(*<standing>).unique.sort.map({ "%MARKS{$_} %words{$_}" }).join('   '),);
}

sub recipe(%r --> List) {
    my @rows = %r<pans>.map(-> %p { ["{%MARKS{%p<standing>}} {%LANGUAGE-NAMES{%p<target>}}", %p<words>, %p<provider_record> ?? "{%p<provider_record><title>} {%p<provider_record><version>}" !! '', %p<why> // ''] });
    my %pan  = %r<pans>.first(*<code>) // {};
    (
        |folded(%r<problem>), '', 'for example   ' ~ %r<example><words>,
        'promise       ' ~ %r<promise><id>, |folded(%r<promise><always>, :indent(' ' x 14), :width(58)), '',
        |table(@rows), '', |(|%pan<code>.lines.map('    ' ~ *), '' if %pan),
        |(%pan<provider_record> ?? ("credit        {%pan<provider_record><authors>.join(', ')}", "licence       {%pan<provider_record><rights><licence>}", "source        {%pan<provider_record><source_url>}", '') !! ()),
        "next:  srcpans plan {%r<recipe>} --for {%pan<target> // 'raku'} --as NAME --promise PROMISE",
    ).List;
}

sub prompt(%r --> List) {
    (|%r<prompt>.lines.map({ |(folded($_, :width(70), :indent('  '))) }), '',
     'Paste it into your coding assistant. To make it a habit, keep it in',
     'AGENTS.md or CLAUDE.md. srcpans init does that for you.', '',
     'next:  srcpans init').List;
}

sub status(%r --> List) {
    my %intent = %r<intent>;
    my @rows   = %r<bindings>.map(-> %b { ["{%b<drift> ?? %MARKS<failed> !! %MARKS{%b<kind> eq 'local' ?? 'native' !! %b<kind>}} {%b<name>}", "{%b<title>} {%b<version>}", %b<promise>] });
    my @drift  = %r<bindings>.map(-> %b { |%b<drift>.map({ "  {%b<name>}: $_" }) });
    my $home   = %r<bindings>.first(*<opportunity>);
    (
        'purpose     ' ~ (%intent<valid> ?? "said in {%intent<file>.IO.basename}, {+%intent<promises>} promises of its own" !! %intent<message>), '',
        |(|table(@rows), '' if @rows), |(|@drift, '' if @drift),
        |("needs       {%r<runtimes>.keys.sort.join(', ')}", '' if %r<runtimes>),
        'next:  ' ~ after-status(%intent, @drift, $home),
    ).List;
}

my constant %ALERT-WORDS = %(
    flaw            => 'has a known flaw',
    withdrawn       => 'was withdrawn by its authors',
    'new-version'   => 'has a newer version',
    clear           => 'nothing known',
    'versions-only' => 'no new version; nobody lists its flaws',
    'not-watched'   => 'not watched: keep an eye on it yourself',
    'not-checked'   => 'not checked lately',
);
my constant %ALERT-MARKS = %( flaw => 'failed', withdrawn => 'failed', 'new-version' => 'needs-recheck', clear => 'done' );

sub alerts(%r --> List) {
    my @operations = %r<operations>.list;
    my @rows = @operations.map(-> %o { ["{%MARKS{%ALERT-MARKS{%o<standing>} // 'needs-recheck'}} {%o<name>}", (%o<is-ours> && %o<version> ?? 'yours, in place of ' !! '') ~ "{%o<title>} {%o<version>}".trim, %ALERT-WORDS{%o<standing>}] });
    my @said = @operations.map(-> %o { |%o<alerts>.map(-> %a { |folded("{%o<name>}: {%a<words>}", :indent('  ')), "    {%a<url>}" }) });
    my $ours = @operations.first({ .<is-ours> and .<alerts>.elems });
    (
        |(|table(@rows), '' if @rows), |(|@said, '' if @said),
        |('Your own code may share a flaw with what it replaced. Look before you decide.', '' if $ours),
        'It covers the packages named here, not what they bring with them.', '', 'next:  ' ~ (@said ?? 'srcpans status' !! 'srcpans find "what you want to do"'),
    ).List;
}

sub after-status(%intent, @drift, $home --> Str) {
    return 'srcpans init' unless %intent<present>;
    return 'srcpans help plan' if @drift;
    return "srcpans inhouse {$home<name>} --to raku" if $home;
    'srcpans find "what you want to do"';
}

sub plan(%r --> List) {
    my %s = %r<selected>;
    (
        |table((
            ['uses', "{%s<title>} {%s<version>}, {%s<words>.lc}"], ['why', %s<why>], ['promise', %r<promise><consumer>],
            ['licence', %r<rights><licence>], ['needs', %r<prerequisites>.join(', ')], ['effects', %r<contract><effects>.join(', ') || 'none: it only works out an answer'],
            |%r<alternatives>.map({ ['or', "{.<provider>}, {.<words>.lc}"] }),
        )), '', 'Nothing has changed. This plan is kept on this machine.', '',
        "next:  srcpans prepare {%r<binding>} --plan {%r<id>}",
    ).List;
}

sub prepared(%r --> List) {
    (|table((['uses', %r<provider><title>], ['would change', %r<files>.join(', ')])), '', 'It is laid out beside the project, not in it.', '', "next:  srcpans test {%r<binding>}").List;
}

my constant %CHECK-WORDS = %( conformance => 'worked examples', refusals => 'bad input refused', guarantees => 'made-up input', comparison => 'against', promise => 'your own test', published-evidence => 'published checks' );

sub checks-table(@checks --> List) {
    table(@checks.map(-> %c {
        my $mark = %c<outcome> eq 'pass' ?? %MARKS<done> !! %c<outcome> eq 'fail' ?? %MARKS<failed> !! %MARKS<needs-recheck>;
        ["$mark {%CHECK-WORDS{%c<name>} // %c<name>}{%c<with> ?? " {%c<with>}" !! ''}", detail-of(%c)];
    }));
}

sub detail-of(%c --> Str) {
    return %c<why> if %c<why>;
    return "{%c<failed>} of {%c<passed> + %c<failed>} differ" ~ (%c<fixes> ?? "; {%c<fixes>} of them put right what it gets wrong" !! '') if %c<outcome> eq 'differs';
    return %c<discrepancy><words> if %c<discrepancy>;
    "{%c<passed>} passed" ~ (%c<tests> ?? ": {%c<tests>.join(', ')}" !! '');
}

sub trial(%r --> List) {
    my %bad  = %r<checks>.first({ .<required> and .<outcome> eq 'fail' }) // {};
    my $case = %bad<discrepancy>;
    (
        |checks-table(%r<checks>), '',
        |(|table((['given', short($case<inputs>)], ['expected', short($case<expected> // 'every item, in order')], ['got', short($case<got>)])), '' if $case<inputs>),
        |('Nothing in the project has changed.', '' unless %r<ok>),
        %r<ok> ?? "next:  srcpans review {%r<binding>}" !! %r<code> eq 'PROMISE_FAILED' ?? "next:  repair it, then prepare and test {%r<binding>} again" !! "next:  srcpans test {%r<binding>}",
    ).List;
}

sub short($value --> Str) {
    my $text = $value ~~ Str ?? $value !! $value.raku.subst(/^ '$'/, '');
    $text.chars > 66 ?? $text.substr(0, 63) ~ '…' !! $text;
}

sub review(%r --> List) {
    my @needs = %r<runtimes_after>.sort(*.key).map({ "{%LANGUAGE-NAMES{.key}} for {.value.join(', ')}" });
    (
        |table((
            ['in use now', %r<in_use> // 'nothing yet'], ['would use', %r<proposed><provider><title>], ['promise', %r<promise>],
            ['licence', %r<rights><licence>], ['still needs', @needs.join('; ')],
        )), '', |checks-table(%r<checks>), '',
        |(%r<ok> ?? (|%r<patch>.lines.head(60).map('  ' ~ *), '', "change        {%r<change>}", '',
            'A listed reviewer says yes by signing it:', "  {how-to-approve(%r<change>)}", '', "next:  srcpans accept {%r<change>.substr(0, 16)}")
          !! ("It is held. {%r<in_use> // 'Nothing'} stays in use.", '', "next:  repair it, then prepare and test {%r<binding>} again")),
    ).List;
}

sub accepted(%r --> List) {
    ("{%MARKS<done>} You kept hold of what runs: this is exactly the change that was reviewed.", '', |table((['changed', %r<files>.join(', ')], ['the way back', "srcpans rollback {%r<change>.substr(0, 16)}"])), '',
     "next:  git add {%r<files>.join(' ')} && git commit").List;
}

sub simply(%r --> List) {
    my @said = |(%r<said> // []).list, |(%r<files> // []).list.map('  ' ~ *);
    (|@said, |('' if @said), 'next:  ' ~ (%r<command> // (%r<next><action> // '' eq 'add-promise' ?? 'iz4 add' !! 'srcpans status'))).List;
}

# ---- Help

sub help-screen($command --> List) is export {
    return command-help(command-named($command)) if $command.defined and command-named($command);
    my @groups = @COMMANDS.map(*<group>).unique;
    my $width  = @COMMANDS.map(*<name>.chars).max;
    (
        "{BRAND} srcpans help: every command", '',
        |@groups.map(-> $group { |($group, |@COMMANDS.grep(*<group> eq $group).map({ "  {.<name>.fmt("%-{$width}s")}  {.<does>}" }), '') }),
        'Every command takes --json, --project FOLDER and --offline.', '', 'next:  srcpans help plan',
    ).List;
}

sub command-help(%c --> List) {
    ("{BRAND} srcpans {%c<name>}: {%c<does>}", '', '  ' ~ %c<usage>, |('', |folded(%c<more>) if %c<more>), '', 'next:  ' ~ %c<example>).List;
}
