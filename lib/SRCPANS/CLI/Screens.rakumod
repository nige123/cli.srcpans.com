# Copyright Nige Ltd. Author: Nigel Hamilton.
# Each result as a person reads it: the title, where things stand, and the
# one thing to do next.  Plain words; Dress colours them.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::CLI::Dress;
use SRCPANS::Port::Draft;
use SRCPANS::CLI::Commands;
use SRCPANS::CLI::Screens::Evidence;
use SRCPANS::Change::Authority;
use SRCPANS::Change::Baseline;
use SRCPANS::Catalogue::Maturity;
use SRCPANS::Catalogue::Search;
use SRCPANS::Review::Judge;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::CLI::Screens;

sub screen-for(Str $command, %r --> List) is export {
    my @body = do given $command {
        when 'find'              { found(%r)     }
        when 'solve'             { solved(%r)    }
        when 'show'              { %r<maturity> ?? capability(%r) !! recipe(%r) }
        when 'registry'          { registry(%r)  }
        when 'deps'              { dependencies(%r) }
        when 'propose'           { proposal(%r)  }
        when 'trust'             { trusted(%r)   }
        when 'release'  { %r<provenance> ?? kit(%r) !! evidence(%r) }
        when 'evidence' { evidence(%r) }
        when 'promises'          { who-uses(%r)  }
        when 'upstream'          { came-from(%r) }
        when 'prompt'            { prompt(%r)    }
        when 'status'            { status(%r)    }
        when 'alerts'            { alerts(%r)    }
        when 'baseline'          { baseline(%r)  }
        when 'plan'              { plan(%r)      }
        when 'test'              { trial(%r)     }
        when 'review'            { review(%r)    }
        when 'prepare' | 'inhouse' | 'rollback' { %r<origin> ?? function-read(%r) !! prepared(%r) }
        when 'accept'            { accepted(%r)  }
        when 'port'              { ported(%r)    }
        when 'contribute'        { given-away(%r) }
        when 'update'            { updated(%r)   }
        when 'version'           { (|logo-lines(), '', |simply(%r)) }
        default                  { simply(%r)    }
    };
    ("{BRAND} srcpans $command: {%r<message>}", '', |@body).List;
}

sub found(%r --> List) {
    return (phrase('screens.try-fewer-or-plainer-words'), '', 'next:  srcpans find "another way to say it"') if not %r<recipes> and not %r<untested>;
    return (|leads-found(%r), '', "next:  srcpans show {%r<untested>[0]<slug>}") unless %r<recipes>;
    my @shown = %r<recipes>.head(5);
    my @rows  = @shown.map(-> %f { [%f<recipe>, standing-of(%f), %f<title>] });
    my $more  = %r<recipes> - @shown;
    (
        |table(@rows), |(phrase('screens.and-more-with-json', :$more) if $more > 0), '',
        "found by {@shown[0]<why>.join(', ')}", |legend(@shown.map(*<pans>.Slip)), '',
        |(@shown.grep(*<approved>).map({ "approved by your organisation: {.<recipe>}" }), '' if @shown.first(*<approved>)),
        |(%r<registry>, '' if %r<registry>),
        |(|leads-found(%r), '' if %r<untested>),
        "next:  srcpans show {is-only-faint(@shown[0]) && %r<untested> ?? %r<untested>[0]<slug> !! @shown[0]<slug>}{%r<target> ?? " --for {%r<target>}" !! ''}",
    ).List;
}

#| Each part of a private registry's answer that a person wants to see.
sub registry(%r --> List) {
    return prepared(%r) if %r<candidate>;
    return used-here(%r<report><uses>, %r<sent>) if %r<report> and %r<report><uses>;
    return ("read and sign it at  %r<page>", '', 'next:  ask a reviewer to look').List if %r<page>;
    return table(%r<uses>.map({ ["✓ {.<name>}", .<recipe>, .<why>] })).List if %r<uses>;
    return () unless %r<you>;
    (
        "you are       {%r<you><name>}, a {%r<you><role>}{" for {%r<you><project>}" if %r<you><project>}",
        "policy        {%r<policy> ?? "revision {%r<policy><revision>}, {%r<policy><digest>.substr(0, 12)}" !! 'none yet, so nothing can be approved'}",
        '', 'next:  srcpans registry check',
    ).List;
}

sub used-here(@uses, Bool $sent --> List) {
    my @rows = @uses.map({ [.<name>, "{.<recipe>}\@{.<version>}", .<own_promise>, .<passed> ?? 'its tests passed' !! 'not shown to hold', .<relation>] });
    (|table(@rows), '', $sent ?? 'next:  srcpans registry check' !! 'next:  srcpans registry usage --send').List;
}

#| What is worth doing first, with its reasons; what stays, in a line.
sub dependencies(%r --> List) {
    my @worth = %r<findings>.grep({ .<advice> eq any(<reuse adopt combine look>) });
    my @kept  = %r<findings>.grep({ .<advice> eq 'keep' });
    my $first = @worth.first({ .<next> });
    (
        |decisions((%r<decisions> // []).list),
        |@worth.head(MOST-SHOWN).map({ |(|about-one($_), '') }),
        |(phrase('screens.and-more-with-json', more => @worth - MOST-SHOWN), '' if @worth > MOST-SHOWN),
        |(|folded(phrase('review.also-keep', count => +@kept, names => @kept.map(*<name>).join(', '))), '' if @kept),
        |%r<unknown>.map({ |folded(phrase('review.cannot-tell', what => $_)) }), '',
        |(|folded(phrase('review.shared', file => %r<shared><file>, told => %r<shared><told>, kept => %r<shared><kept>)), '' if %r<shared>),
        'next:  ' ~ ($first ?? $first<next> !! %r<shared> ?? 'read it before you send it' !! 'srcpans deps review --export review.md'),
    ).List;
}

sub about-one(%f --> List) {
    my $places = +%f<uses>;
    my @size   = |("$places place{'s' if $places != 1} to change" if $places), |("brings %f<brings> more with it" if %f<brings>);
    (
        "  {%f<name>}: {phrase(%ADVICE{%f<advice>})}",
        |folded(%f<why>, indent => '    '),
        |(|folded("mind: %f<mind>", indent => '    ') if %f<mind> and %f<mind> ne 'nothing known'),
        |(|folded("here: %f<here>", indent => '    ') if %f<here>),
        |("    {@size.join(', ')}" if @size),
        |("    %f<page>" if %f<page>),
    ).List;
}

#| The same answer an agent gets, laid out for a person.
sub solved(%r --> List) {
    my @rows = <uses by licence source checked>.grep({ %r{$_} }).map({ [$_, $_ eq 'checked' ?? "{%r<checks>} checks passed on {%r<checked>}" !! %r{$_}] });
    (
        |(|table(@rows), '' if @rows),
        |(|%r<snippet>.lines.map('    ' ~ *), '' if %r<snippet>),
        |(%r<leads> // []).map({ "  ? {.<task>}: {.<packages>.map({ "{.<name>} ({.<licence>})" }).join(', ') || phrase('agent.none-named')}" }), |('' if %r<leads>),
        'next:  ' ~ %r<next>,
    ).List;
}

#| Shown apart from recipes, and never with a tick.
sub leads-found(%r --> List) {
    my @rows = %r<untested>.map({ ["? {.<slug>}", phrase('screens.not-tested-yet'), .<title>] });
    table(@rows).List;
}

sub capability(%r --> List) {
    my %state = %r<maturity>;
    my @found = %r<leads>.head(8).map({ [.<package>.split('@')[0].subst('pkg:', ''), .<version>, .<licence> || .<rights>] });
    (
        |folded(%r<does>), '',
        |("in, out       {%r<takes>} -> {%r<gives>}" if %r<takes>), |('promise       ' ~ %r<always> if %r<always>),
        "checked       {maturity-in-words(%state<verification>)}", "licences      {maturity-in-words(%state<rights>)}", "known flaws   {maturity-in-words(%state<security>)}", '',
        |(@found ?? (|table(@found), '', phrase('screens.a-lead-is-a-place-to-start')) !! (phrase('screens.nobody-found-a-package-yet'),)), '',
        'next:  srcpans find "something close to it"',
    ).List;
}

sub proposal(%r --> List) {
    my @rows = %r<capabilities>.head(8).map({ [.<slug>, .<recipe> ?? 'has a recipe' !! phrase('screens.not-tested-yet'), .<why>] });
    (
        "package       {%r<package><package>}", "licence       {%r<package><licence> || %r<package><rights_why>}", '',
        |(|table(@rows), '' if @rows), phrase('screens.a-proposal-is-a-start'), '',
        @rows ?? "next:  srcpans show {%r<capabilities>[0]<slug>}" !! 'next:  srcpans find "what it does"',
    ).List;
}

#| One language says its standing in words; all of them, as a row of marks.
sub standing-of(%f --> Str) {
    return "{%MARKS{%f<pans>[0]<standing>}} {%f<pans>[0]<words>}" if %f<pans> == 1;
    %f<pans>.map({ %MARKS{.<standing>} ~ ' ' ~ .<target> }).grep({ not .starts-with(%MARKS<none>) }).join('  ');
}

sub legend(@pans --> List) {
    my %words = native => 'native', bridged => phrase('screens.through-another-language'), 'needs-recheck' => 'needs recheck', none => phrase('screens.no-mix-yet');
    (@pans.map(*<standing>).unique.sort.map({ "%MARKS{$_} %words{$_}" }).join('   '),);
}

sub recipe(%r --> List) {
    my @rows = %r<pans>.map(&pan-row);
    my %pan  = %r<pans>.first(*<code>) // {};
    (
        |folded(%r<problem>), '', 'for example   ' ~ %r<example><words>,
        'promise       ' ~ %r<promise><id>, |folded(%r<promise><always>, :indent(' ' x 14), :width(58)), '',
        |table(@rows), '', |(|%pan<code>.lines.map('    ' ~ *), '' if %pan),
        |(%pan<provider_record> ?? (
            "credit        {%pan<provider_record><authors>.join(', ')}",
            "licence       {%pan<provider_record><rights><licence>}",
            "source        {%pan<provider_record><source_url>}",
            '',
        ) !! ()),
        "next:  srcpans plan {%r<recipe>} --for {%pan<target> // 'raku'} --as NAME --promise PROMISE",
    ).List;
}

sub prompt(%r --> List) {
    (|%r<prompt>.lines.map({ |(folded($_, :width(70), :indent('  '))) }), '',
     phrase('screens.paste-it-into-your-coding'),
     phrase('screens.agents-md-or-claude-md'), '',
     'next:  srcpans init').List;
}

sub status(%r --> List) {
    my %intent = %r<intent>;
    my @rows   = %r<bindings>.map(-> %b { ["{mark-of(%b)} {%b<name>}", "{%b<title>} {%b<version>}", %b<promise>] });
    my @drift  = %r<bindings>.map(-> %b { |%b<drift>.map({ "  {%b<name>}: $_" }) });
    my $home   = %r<bindings>.first(*<opportunity>);
    (
        'purpose     ' ~ (%intent<valid> ?? phrase(
            'screens.promises-of-its-own',
            file     => %intent<file>.IO.basename,
            promises => +%intent<promises>,
        ) !! %intent<message>), '',
        |(|table(@rows), '' if @rows), |(|@drift, '' if @drift),
        |("needs       {%r<runtimes>.keys.sort.join(', ')}", '' if %r<runtimes>),
        'next:  ' ~ after-status(%intent, @drift, $home),
    ).List;
}

my constant %ALERT-WORDS = %(
    flaw            => 'screens.has-a-known-flaw',
    withdrawn       => 'screens.was-withdrawn-by-its-authors',
    'new-version'   => 'screens.has-a-newer-version',
    clear           => 'screens.nothing-known',
    'versions-only' => 'screens.no-new-version-nobody-lists',
    'not-watched'   => 'screens.not-watched-keep-an-eye',
    'not-checked'   => 'screens.not-checked-lately',
);
my constant %ALERT-MARKS = %( flaw => 'failed', withdrawn => 'failed', 'new-version' => 'needs-recheck', clear => 'done' );

sub alerts(%r --> List) {
    my @operations = %r<operations>.list;
    my @rows = @operations.map(&alert-row);
    my @said = @operations.map(-> %o { |%o<alerts>.map(-> %a { |folded("{%o<name>}: {%a<words>}", :indent('  ')), "    {%a<url>}" }) });
    my $ours = @operations.first({ .<is-ours> and .<alerts>.elems });
    (
        |(|table(@rows), '' if @rows), |(|@said, '' if @said),
        |(phrase('screens.your-own-code-may-share'), '' if $ours),
        phrase('screens.it-covers-the-packages-named'), '', 'next:  ' ~ (@said ?? 'srcpans status' !! 'srcpans find "what you want to do"'),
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
            ['licence', %r<rights><licence>], ['needs', %r<prerequisites>.join(', ')], ['effects', %r<contract><effects>.join(', ') || phrase('screens.none-it-only-works-out')],
            |%r<alternatives>.map({ ['or', "{.<provider>}, {.<words>.lc}"] }),
        )), '', |ahead(%r<outlook>), phrase('screens.nothing-has-changed-this-plan'), '',
        "next:  srcpans prepare {%r<binding>} --plan {%r<id>}",
    ).List;
}

#| What is covered, what is signed, and the way back.
sub ahead($outlook --> List) {
    return () without $outlook;
    my @promises = $outlook<promises>.map({ ["{%MARKS{.<covered> ?? 'done' !! 'needs-recheck'}} {.<whose>}", .<promise>, .<covered> ?? .<why> // "tested by {.<by>.join(', ')}" !! .<why>] });
    (|table(@promises), '', |table((
        ['signed checks', $outlook<evidence><why>], ['publisher', $outlook<publisher><why>],
        ['adds', $outlook<dependencies><added>.join(', ') || 'nothing'], ['tells', $outlook<disclosure>], ['way back', $outlook<rollback>],
        |($outlook<keep> ?? (['or keep', $outlook<keep>],) !! ()),
    )), '').List;
}

#| A function in somebody's repository, before anybody writes their own.
sub function-read(%r --> List) {
    my %o = %r<origin>;
    (
        "%o<repository>/blob/%o<commit>/%o<path>#L{%o<lines>[0]}-L{%o<lines>[1]}", '',
        |(%r<text> ?? in-plain-lines(%r<text>) !! folded(%r<withheld>)), '',
        "next:  write yours, then srcpans inhouse %r<binding> --to raku --from … --candidate FILE",
    ).List;
}

#| Somebody else's text, with nothing in it a terminal would act on.
sub in-plain-lines(Str $text --> List) { $text.lines.map({ '  ' ~ .subst(/ <:C> /, ' ', :g) }).List }

sub prepared(%r --> List) {
    (
        |table((['uses', %r<provider><title>], ['would change', %r<files>.join(', ')])),
        '',
        phrase('screens.it-is-laid-out-beside'),
        '',
        "next:  srcpans test {%r<binding>}",
    ).List;
}

my constant %CHECK-WORDS = %(
    conformance          => 'screens.worked-examples',
    refusals             => 'screens.bad-input-refused',
    guarantees           => 'screens.made-up-input',
    comparison           => 'screens.against',
    promise              => 'screens.your-own-test',
    published-evidence   => 'screens.published-checks',
);

sub name-of-check(Str $name --> Str) {
    my $key = %CHECK-WORDS{$name};
    $key ?? phrase($key) !! $name;
}

sub checks-table(@checks --> List) {
    table(@checks.map(-> %c {
        my $mark = %c<outcome> eq 'pass' ?? %MARKS<done> !! %c<outcome> eq 'fail' ?? %MARKS<failed> !! %MARKS<needs-recheck>;
        ["$mark {name-of-check(%c<name>)}{%c<with> ?? " {%c<with>}" !! ''}", detail-of(%c)];
    }));
}

sub detail-of(%c --> Str) {
    return %c<why> if %c<why>;
    return "{%c<failed>} of {%c<passed> + %c<failed>} differ" ~ (%c<fixes> ?? phrase('screens.how-many-put-right', fixes => %c<fixes>) !! '') if %c<outcome> eq 'differs';
    return %c<discrepancy><words> if %c<discrepancy>;
    "{%c<passed>} passed" ~ (%c<tests> ?? ": {%c<tests>.join(', ')}" !! '');
}

sub trial(%r --> List) {
    my %bad  = %r<checks>.first({ .<required> and .<outcome> eq 'fail' }) // {};
    my $case = %bad<discrepancy>;
    (
        |checks-table(%r<checks>), '',
        |what-differed($case),
        |(phrase('screens.nothing-in-the-project'), '' unless %r<ok> or %r<scope>),
        |known-failures(%r<scope>),
        %r<ok> || %r<scope> ?? "next:  srcpans review {%r<binding>}" !! %r<code> eq 'PROMISE_FAILED' ?? phrase('screens.next-repair-it-then-prepare', binding => %r<binding>) !! "next:  srcpans test {%r<binding>}",
    ).List;
}

#| The tests that fail with and without it, and what a yes would not cover.
sub known-failures($scope --> List) {
    return () unless $scope;
    (
        phrase('baseline.fail-either-way'), |$scope<known_failures>.map({ |(|folded("✗ {.<file>}", :indent('  ')), "      {.<words>.head // ''}") }), '',
        |folded(phrase('baseline.covers', revision => $scope<revision>.substr(0, 12))), '',
    ).List;
}

sub baseline(%r --> List) {
    (
        "{%r<passed> // 0} of {%r<linked> // 0} linked tests pass here, at {(%r<revision> // '').substr(0, 12)}", '',
        |(%r<failures> // []).list.map({ |("  {%MARKS<failed>} {.<file>}{.<steady> ?? '' !! "  ({.<why>})"}", |.<words>.head(3).map('      ' ~ *)) }),
        |(%r<not_run> // []).list.map({ "  {%MARKS<needs-recheck>} {.<file>}  {.<why>}" }), |('' if %r<failures> || %r<not_run>),
        'next:  srcpans find "what you want to do"',
    ).List;
}

#| The case that failed, side by side.  A trial that passed has none.
sub what-differed($case --> List) {
    return () unless $case and $case<inputs>;
    (
        |table((
            ['given', short($case<inputs>)],
            ['expected', short($case<expected> // phrase('screens.every-item-in-order'))],
            ['got', short($case<got>)],
        )),
        '',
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
            [phrase('screens.in-use-now'), %r<in_use> // 'nothing yet'], ['would use', %r<proposed><provider><title>], ['promise', %r<promise>],
            ['licence', %r<rights><licence>], ['still needs', @needs.join('; ')],
        )), '', |checks-table(%r<checks>), '',
        |known-failures(%r<scope>),
        |(%r<change> ?? (|%r<patch>.lines.head(60).map('  ' ~ *), '', "change        {%r<change>}", '',
            phrase('screens.a-listed-reviewer-says-yes'), "  {how-to-approve(%r<change>, |(scope => scope-line($_) with %r<scope>))}", '', "next:  srcpans accept {%r<change>.substr(0, 16)}")
          !! (phrase('screens.it-is-held-stays', in-use => (%r<in_use> // 'Nothing')), '', phrase('screens.next-repair-it-then-prepare', binding => %r<binding>))),
    ).List;
}

#| A port that has begun, or how far it has come.
sub ported(%r --> List) {
    return (|%r<files>.map('  ' ~ *), '', phrase('port.write-it', file => "run.{code-ending(%r<to>)}"), '', phrase(%r<style><standing> eq 'resolved' ?? 'port.style-is-here' !! 'port.style-is-not', |(%r<style><skill folder>:p).grep(*.value.defined).hash), %r<ai_reading>, '', "next:  srcpans port check %r<folder>").List unless %r<checks>;
    my %bad   = %r<checks>.first({ .<required> and .<outcome> eq 'fail' }) // {};
    my $apart = %r<checks>.first(*<first_difference>);
    (
        |checks-table(%r<checks>), '',
        |what-differed(%bad<discrepancy>),
        |(phrase('port.they-differ', case => $apart<first_difference><case>), '' if $apart),
        %r<ok> ?? "next:  {phrase('port.give-it', where => %r<send>)}" !! "next:  srcpans port check %r<folder>",
    ).List;
}

sub given-away(%r --> List) {
    my @files = %r<files>.map('  ' ~ *);
    return (|@files, '', "next:  {phrase('contribution.send-it', where => %r<send>)}").List if %r<send>;
    (|@files, '', phrase('contribution.read-it'), '', phrase('contribution.sign-it'), "  {how-to-approve(%r<id>, says => MAY-LEAVE)}", '', "next:  srcpans contribute check %r<folder>").List;
}

sub accepted(%r --> List) {
    (phrase('screens.you-kept-hold-of-what', mark => %MARKS<done>), '', |table((['changed', %r<files>.join(', ')], [phrase('screens.the-way-back'), "srcpans rollback {%r<change>.substr(0, 16)}"])), '',
     "next:  git add {%r<files>.join(' ')} && git commit").List;
}

sub updated(%r --> List) {
    return ('next:  srcpans find "what you want to do"',) unless %r<happened> eq 'updated';
    (
        |table((
            ['was', %r<was>],
            ['now', %r<latest>],
            ['file', %r<file>],
            ['checked', phrase('update.checked')],
        )),
        '', 'next:  srcpans',
    ).List;
}

sub simply(%r --> List) {
    my @said = |(%r<said> // []).list, |(%r<files> // []).list.map('  ' ~ *);
    (|@said, |('' if @said), |(%r<note> ?? (|folded(%r<note>, width => 76), '') !! ()), 'next:  ' ~ (%r<command> // (%r<next><action> // '' eq 'add-promise' ?? 'iz4 add' !! 'srcpans status'))).List;
}

# ---- Help

sub help-screen($command --> List) is export {
    return command-help(command-named($command)) if $command.defined and command-named($command);
    my @groups = @COMMANDS.map(*<group>).unique;
    my $width  = @COMMANDS.map(*<name>.chars).max;
    (
        phrase('screens.srcpans-help-every-command', brand => BRAND), '',
        |@groups.map(-> $group { |($group, |@COMMANDS.grep(*<group> eq $group).map({ "  {.<name>.fmt("%-{$width}s")}  {.<does>}" }), '') }),
        phrase('screens.every-command-takes-json-project'), '', 'next:  srcpans help plan',
    ).List;
}

sub command-help(%c --> List) {
    ("{BRAND} srcpans {%c<name>}: {%c<does>}", '', '  ' ~ %c<usage>, |('', |folded(%c<more>) if %c<more>), '', 'next:  ' ~ %c<example>).List;
}

sub pan-row(%pan --> Array) {
    my %provider = %pan<provider_record> // {};
    [
        "{%MARKS{%pan<standing>}} {%LANGUAGE-NAMES{%pan<target>}}",
        %pan<words>,
        %provider ?? "{%provider<title>} {%provider<version>}" !! '',
        %pan<why> // '',
    ];
}

#| Code of the project's own is as good as native: it needs no other language.
sub mark-of(%binding --> Str) {
    return %MARKS<failed> if %binding<drift>;
    return %MARKS<native> if %binding<kind> eq 'local';
    %MARKS{%binding<kind>};
}

sub alert-row(%operation --> Array) {
    my $mark     = %MARKS{%ALERT-MARKS{%operation<standing>} // 'needs-recheck'};
    my $software = "{%operation<title>} {%operation<version>}".trim;
    my $replaced = (%operation<is-ours> and %operation<version>);
    [
        "$mark {%operation<name>}",
        $replaced ?? phrase('screens.yours-in-place-of') ~ $software !! $software,
        phrase(%ALERT-WORDS{%operation<standing>}),
    ];
}
