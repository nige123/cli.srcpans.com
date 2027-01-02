# Copyright Nige Ltd. Author: Nigel Hamilton.
# Signed evidence as a person reads it: who said what, what was checked, and
# what it means for the software they run.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::CLI::Dress;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::CLI::Screens::Evidence;

#| Each way a claim can stand, in a word or two, with its mark.
my constant %STANDINGS = %(
    evidenced          => ('done', 'checked'),
    declared           => ('needs-recheck', 'only says so'),
    stale              => ('needs-recheck', 'checked long ago'),
    held               => ('needs-recheck', 'held'),
    failed             => ('failed', 'failed'),
    withdrawn          => ('failed', 'taken back'),
    provider_withdrawn => ('failed', 'its software was taken back'),
);

sub in-words(Str $standing --> Str) {
    my ($mark, $words) = %STANDINGS{$standing};
    "%MARKS{$mark} $words";
}

sub trusted(%r --> List) is export {
    my @rows = (%r<trust><signers> // []).map({ [.<name>, .<may>.sort(*.key).map({ "{.key}: {.value.join(', ')}" }).join('; ') ~ (.<revoked> ?? ' (taken back)' !! '')] });
    (
        |table((['cosign', %r<cosign> ?? %r<cosign><version> !! 'not here'], ['trust list', %r<trust><file>], ['revision', %r<trust><revision>], |(['index', index-in-words(%r<index>)],) xx so(%r<index>))), '',
        |(|table(@rows), '' if @rows),
        'next:  srcpans ' ~ (%r<ok> ?? 'evidence show' !! 'help trust'),
    ).List;
}

sub index-in-words(%index --> Str) {
    return 'not signed yet: srcpans refresh' if %index<signature> eq 'absent';
    "%index<revision>, signed until {%index<good_until>.substr(0, 10)}{' (past its date: srcpans refresh)' if %index<stale>}";
}

sub evidence(%r --> List) is export {
    return would-go(%r) if %r<would_go>;
    return in-line(%r<outbox>) if %r<outbox>:exists;
    return statements(%r) if %r<statements>;
    return (|checks-made(%r), '', 'next:  srcpans evidence show').List if %r<checks>;
    ('next:  srcpans evidence show',);
}

sub would-go(%r --> List) {
    my @each = %r<would_go><statements>.map({ [.<kind>, .<names>.join(', '), .<records> ?? phrase('sending.record-goes', count => +.<records>) !! phrase('sending.only-statement')] });
    (|table(@each), '', "next:  srcpans evidence send %r<folder> --agree %r<would_go><agree>").List;
}

#| A recipe as a folder: what is in it, or how it stands to the signed one.
sub kit(%r --> List) is export {
    return (|%r<files>.map('  ' ~ *), '', |(|%r<unsettled>.map({ "still to settle: $_" }), '' if %r<unsettled>), "next:  read {%r<folder>}/README.md").List if %r<files>;
    return (|checks-made(%r), '', "next:  srcpans release verify %r<folder>").List if %r<folder>;
    my @apart = <changed missing added>.map(-> $how { |(%r{$how} // []).map({ ["$how", $_] }) });
    (
        |table((['release', "{%r<recipe><name>} {%r<recipe><version>}, {%r<recipe><target>}"], ['provenance', %r<provenance>.substr(0, 16)], |(['signed by', $_] with %r<signer>), |(['checked', .substr(0, 10)] with %r<checked_at>))), '',
        |(|table(@apart.head(3 * MOST-SHOWN)), '' if @apart),
        "next:  {%r<recipe><url>}",
    ).List;
}

sub in-line(@outbox --> List) {
    my @waiting = @outbox.grep(*<state> eq 'waiting');
    (|table(@outbox.tail(3 * MOST-SHOWN).map({ [.<kind>, .<state>, .<destination>] })), '', 'next:  srcpans evidence ' ~ (@waiting ?? 'send' !! 'show')).List;
}

sub checks-made(%r --> List) {
    my @checks = (|%r<checks>, |(%r<use-checks> // []));
    table(@checks.map({ ["{%MARKS{.<outcome> eq 'passed' ?? 'done' !! .<outcome> eq 'failed' ?? 'failed' !! 'needs-recheck'}} {.<id>}", .<outcome>] }));
}

sub statements(%r --> List) {
    my @shown = %r<statements>.head(3 * MOST-SHOWN);
    my $more  = %r<statements> - @shown;
    (
        |table(@shown.map({ [.<kind>, .<signer> // 'not known', .<stays>:exists ?? (.<stays> ?? "stays here: {.<why>}" !! "would tell: {.<names>.join(', ')}") !! (.<why> // 'genuine, and trusted here')] })),
        |(phrase('screens.and-more-with-json', :$more) if $more > 0), '',
        'next:  srcpans promises who-uses PROMISE',
    ).List;
}

sub who-uses(%r --> List) is export {
    my @makers = %r<implementations>.map({ [in-words(.<standing>), .<software>, .<target>, .<why>] });
    my @users  = %r<consumers>.map({ [in-words(.<standing>), .<consumer>, .<software> // '', .<why>] });
    (
        |('software that says it keeps it', |table(@makers), '' if @makers),
        |('projects that rely on it', |table(@users), '' if @users),
        phrase('proof.scope'), '',
        'next:  srcpans ' ~ (@makers || @users ?? 'deps review' !! 'help evidence'),
    ).List;
}

sub came-from(%r --> List) is export {
    return (|table((['package', %r<package>], ['published by', %r<publisher> // 'not known'], ['covers', %r<covers>])), '', 'next:  srcpans help upstream').List if %r<covers>;
    my @here   = (%r<here> // []).map({ [.<operation>, .<relation>.subst('-', ' ', :g), .<version> // '', .<relevance>.subst('-', ' ', :g), .<tests>.join(', ')] });
    my @others = (%r<others> // []).map({ [.<consumer>, 'says it runs it', '', .<relevance>.subst('-', ' ', :g), ''] });
    my $first  = (%r<here> // []).first(*<relevance> ne 'not-this-version');
    (
        |(|table((|@here, |@others)), '' if @here or @others),
        phrase('proof.no-leave-to-change'), '',
        'next:  ' ~ ($first ?? "srcpans find --for raku \"what $first<operation> does\"" !! 'srcpans status'),
    ).List;
}

#| A change somebody prepared, as advice: what to do, why, and who else is
#| touched.
sub decisions(@decisions --> List) is export {
    @decisions.map({ |(|decision($_), '') }).List;
}

my constant %ADVICE = %( keep => 'proof.keep', compare => 'proof.compare', investigate => 'proof.investigate' );

sub decision(%d --> List) {
    my $now      = release-in-words(%d<now>);
    my $proposed = release-in-words(%d<proposed>);
    (
        phrase(%ADVICE{%d<advice>}, name => %d<operation>, :$now, :$proposed),
        |(|folded(phrase('proof.because', :$proposed, why => %d<why>.join('; ')), :indent('  ')) if %d<why>),
        "  {phrase(%d<signature> eq 'valid_trusted' ?? 'proof.signed' !! %d<signature> eq 'absent' ?? 'proof.not-signed' !! 'proof.signature-bad')}",
        |%d<others>.map({ "  {other-project($_)}" }),
        "  next:  srcpans {%d<advice> eq 'investigate' ?? 'test' !! 'review'} {%d<operation>}",
    ).List;
}

sub other-project(%o --> Str) {
    return phrase('proof.not-confirmed', consumer => %o<consumer>) unless %o<standing> eq 'evidenced';
    phrase(%o<same_software> ?? 'proof.same-software-there' !! 'proof.other-software-there', consumer => %o<consumer>);
}

sub release-in-words(%of --> Str) { "%of<title> %of<version> (%LANGUAGE-NAMES{%of<language>})" }
