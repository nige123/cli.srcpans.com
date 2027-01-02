# Copyright Nige Ltd. Author: Nigel Hamilton.
# Which failing tests are the candidate's doing.  Each is run on the project as
# it is, twice, and then with the candidate in.  Only a failure that is the
# same all three times was there before; anything less certain holds the
# candidate.  Nothing here turns a failure into a pass.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Document;
use SRCPANS::Project;
use SRCPANS::Project::Intent;
use SRCPANS::Project::TestRun;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Change::Baseline;

#| Each failing test, with a finding: 'same', 'broken' by the candidate,
#| 'undermines' what the candidate must show, or 'unclear' and why.
sub compared-with-before($work, $candidate, @failed --> List) is export {
    return () unless @failed;
    my $before = $work.lay-out-before;
    my @about  = $candidate<binding>, |$candidate<files>.keys.grep({ $_ ne 'srcpans.lock' | 'srcpans.json' });
    a-few-at-a-time($work.tree, @failed, -> %run {
        my $text = $work.tree.add(%run<file>).slurp(:enc<latin-1>);
        my $part = @about.first({ $text.contains($_) });
        my @was  = run-alone($before, %run<file>) xx 2;
        %( file => %run<file>, invariants => %run<invariants>, |finding(@was, run-alone($work.tree, %run<file>), :$part) );
    });
}

#| The failures a project has before anything is tried in it.
sub failures-as-it-is(IO::Path $tree, @failed --> List) is export {
    a-few-at-a-time($tree, @failed, -> %run {
        my @was = run-alone($tree, %run<file>) xx 2;
        my $why = why-not-steady(@was);
        %( file => %run<file>, invariants => %run<invariants>, steady => not($why), |(:$why if $why), |about(@was[0]) );
    });
}

#| As many at once as the project lets iz4 run.
sub a-few-at-a-time(IO::Path $tree, @runs, &each --> List) {
    my $own = git($tree, <config --get iz4.jobs>)<out>.trim;
    my $at-once = $own ~~ / ^ <[1..9]> \d? $ / ?? $own.Int !! 1;
    @runs.batch($at-once).map(-> @few { |(await @few.map(-> %run { start each(%run) })) }).List;
}

sub finding(@was, %now, :$part --> Hash) {
    my %both = before => about(@was[0]), with => about(%now), runs-before => +@was;
    my &said = -> $finding, $key, *%slots { %( :$finding, why => phrase("baseline.$key", |%slots), |%both ) };

    return said('broken', 'passes-without')  if @was.all<passed> and %now<known> and not %now<passed>;
    with why-not-steady([|@was, %now]) { return %( finding => 'unclear', why => $_, |%both ) unless is-broken(@was, %now) }
    return said('broken', 'new-failure', what => new-failures(@was, %now).head // "exit %now<exit>") if is-broken(@was, %now);
    return said('undermines', 'is-about-it', :$part) if $part.defined;
    said('same', 'same-failure');
}

#| Why these runs do not show one steady failure, or nothing.
sub why-not-steady(@runs) {
    return phrase('baseline.not-run')   if @runs.first({ not .<known> });
    return phrase('baseline.sometimes') if @runs.first(*<passed>);
    return phrase('baseline.differs')   if @runs.map({ "{.<exit>} {.<output>}" }).unique > 1;
    Nil;
}

#| A check fails that failed in no run without the candidate.
sub is-broken(@was, %now --> Bool) {
    return False if @was.first({ not .<known> }) or not %now<known>;
    so new-failures(@was, %now);
}

sub new-failures(@was, %now --> List) {
    return () unless %now<failures>;
    %now<failures>.grep({ $_ eq none(@was.map(*<failures>.Slip)) }).List;
}

sub about(%run --> Hash) { %( %run<known exit failures words output>:p.grep(*.value.defined) ) }

#| What an approval of a candidate like this does and does not cover.
sub limited-scope($project, @same, Int :$passed!, Int :$linked! --> Hash) is export {
    %(
        covers         => 'this change only',
        whole_project  => 'not verified',
        revision       => $project.head,
        :$passed,
        :$linked,
        known_failures => @same.map({ %( file => .<file>, invariants => .<invariants>, |(.<before>) ) }).Array,
        comparison     => digest-of(@same.Array),
    );
}

#| The line a reviewer signs beside the change, so that nobody says yes to
#| failing tests without having been told of them.
sub scope-line(%scope --> Str) is export {
    "srcpans scope: this change only, {+%scope<known_failures>} failing before it, {%scope<comparison>.substr(0, 16)}";
}
