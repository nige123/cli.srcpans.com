# Copyright Nige Ltd. Author: Nigel Hamilton.
# Makes evidence: runs the checks, writes down what ran and what happened,
# and has each statement signed.  A failure is signed as readily as a pass.
# It stays on this machine.  Nothing here sends anything.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Contract;
use SRCPANS::Home;
use SRCPANS::Change::Workspace;
use SRCPANS::Evidence::Trial;
use SRCPANS::Project;
use SRCPANS::Project::Intent;
use SRCPANS::Proof::Release;
use SRCPANS::Provider::Adapter;
use SRCPANS::Provider::Worker;
use SRCPANS::Signing::PromiseRef;
use SRCPANS::Signing::Published;
use SRCPANS::Signing::Statement;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Proof::Maker;

has $.pack is required;
has $.profile is required;
has $.catalogue is required;
has $.project;
has $.trust is required;            # names who should have published what

my constant %OUTCOMES = %( pass => 'passed', fail => 'failed' );

method !keep-record(%record --> Str) { $!pack.add-object(record-bytes(%record)) }
method !keep-value($value --> Str)   { $!pack.add-object(canonical($value).encode) }

#| Sign one statement and give back its digest.
method sign(Str $kind, Str $name, Str $subject, %predicate --> Str) {
    my $bytes = statement-bytes($kind, $name, $subject, %predicate);
    $!pack.add-bundle($!profile.sign($bytes));
    digest-of-bytes($bytes);
}

# ---- A release: what it is made of, before anybody says it works

#| The records of one provider for one recipe, each by its digest.
#|   provenance   the bytes of a kit's own record, when there is a kit
method release(%recipe, Str $target, %provider, %rights, Blob :$provenance --> Hash) {
    my %record  = provider-record(%provider);
    my %digests = provider_sha256 => self!keep-record(%record), lineage_sha256 => self!keep-record(lineage-record(%provider, :$!trust)),
                  rights_sha256 => self!keep-record(%( schema => 'srcpans.rights/1', |%rights ));
    %digests<provenance_sha256> = $!pack.add-object($_) with $provenance;
    self!keep-value(%recipe<cases>);
    my %promise = published-promise(%recipe);
    my $release = self!keep-record(release-record($!catalogue, %recipe, $target, %digests, [%promise,]));
    %( |%digests, release_sha256 => $release, :%promise, runtime => %record<runtime> );
}

method sign-release(%recipe, Str $target, %made --> Str) {
    self.sign('release', "{%recipe<slug>}-$target", %made<release_sha256>, %(
        recipe => %recipe<slug>, version => %recipe<release>, :$target, promises => [%made<promise>,],
        |(<provider_sha256 lineage_sha256 rights_sha256>.map({ $_ => %made{$_} })),
    ));
}

# ---- An implementation, and how its checks went

#| Say that this software keeps the recipe's promise, and report the trial.
#|   tree      where the project's own code is, when it is that
method implementation(%recipe, Str $target, %provider, %rights, IO::Path :$tree, Blob :$provenance --> Hash) {
    my %made  = self.release(%recipe, $target, %provider, %rights, :$provenance);
    my %trial = self!tried(%recipe, %provider, $tree);
    my $name  = "{%recipe<slug>}-{%provider<id>}";
    my $claim = self.sign('implementation', $name, %made<provider_sha256>, %(
        promise => %made<promise>, software => "{$!profile.speaks-for}/{%recipe<slug>}-{%provider<language>}",
        revision => revision-of(%provider), target => target-in-words(%made<runtime>), release_sha256 => %made<release_sha256>,
    ));
    my @checks = %trial<checks>.grep(*<id> ne 'comparison').map({ %( |(.<id outcome>:p) ) });
    my $report = self!report($name, %made<provider_sha256>, $claim, %trial, @checks, suite => digest-of(%recipe<cases>), runtime => %made<runtime>);
    %( :$claim, :$report, :@checks, provider => %made<provider_sha256>, release => %made<release_sha256> );
}

sub revision-of(%provider --> Str) { %provider<digest> ?? "sha256:%provider<digest>" !! "{%provider<version>} {adapter-identity(%provider<adapter>)}" }

method !tried(%recipe, %provider, $tree --> Hash) {
    my $contract = $!catalogue.contract-of(%recipe);
    my %where    = |(artefact => kept-artefact($_) with %provider<artefact>), |(project => $_ with $tree);
    my $trial    = SRCPANS::Evidence::Trial.new(:$contract, :%provider, cases => %recipe<cases>, |%where);
    %( schema => 'srcpans.report/1', checks => $trial.checks.map(&as-reported).Array );
}

#| A check as every report writes it: what it is called, how it went in the
#| words the signed statement uses, and whatever else it found.
sub as-reported(%check --> Hash) {
    my %detail = %check.grep({ .value.defined and .key eq none(<name outcome>) });
    %( |%detail, id => %check<name>, outcome => %OUTCOMES{%check<outcome>} // 'skipped' );
}

#| The signed report: what ran, where, when, and each outcome.
method !report(Str $name, Str $subject, Str $claim, %report, @checks, Str :$suite!, :%runtime, *%seen --> Str) {
    my %environment = schema => 'srcpans.environment/1', :%runtime, isolation => isolation();
    self.sign('verification', $name, $subject, %(
        claim_sha256       => $claim,
        run_id             => "srcpans-{digest-of-text("{now} $*PID {(^1_000_000_000).pick}").substr(0, 16)}",
        finished_at        => DateTime.now(:0timezone).truncated-to('second').Str,
        suite_sha256       => $suite,
        environment_sha256 => self!keep-record(%environment),
        report_sha256      => self!keep-record(%report),
        checks             => @checks.Array,
        limitations        => [phrase('proof.limit-finite'), phrase('proof.limit-this-machine')],
        |%seen,
    ));
}

# ---- A project relying on one

#| Say that this project relies on that software for a promise of its own, and
#| report what its own tests said with the lock that is there now.
#|   mapping   how the project's promise compares, as a person judged it
#|   because   why, which is needed unless the two are the same
#|   only-say  say it and check nothing, which is then all anybody sees
method reliance(Str $name, %binding, Str $claim, %made, Str :$mapping!, Str :$because, Bool :$only-say --> Hash) {
    stop-with('CHOICE_REQUIRED', phrase('proof.say-why', :$mapping)) if $mapping ne 'exact' and not $because;
    stop-with('PROMISE_REQUIRED', phrase('proof.no-promise-to-sign', :$name)) if rests-on-recipe(%binding<promise>);
    my %intent = governing-intent($!project.folder);
    my $record = self!keep-record(consumer-record($!project, $name, %binding, provider_sha256 => %made<provider>, :$mapping, |(:$because with $because)));
    my $use    = self.sign('reliance', $name, $record, %(
        consumer       => $!profile.speaks-for,
        revision       => $!project.head,
        local_promise  => promise-ref(%intent, %binding<promise><consumer>),
        required_promise => published-promise($!catalogue.wanted-recipe(%binding<recipe>)),
        :$mapping,
        implementation_statement_sha256 => $claim,
        provider_sha256 => %made<provider>,
        binding_sha256  => self!keep-value(%binding),
    ));
    return %( :$use ) if $only-say;
    %( :$use, |self!use-report($name, $record, $use, %binding, %made) );
}

method !use-report(Str $name, Str $record, Str $use, %binding, %made --> Hash) {
    my %went   = how-promises-went($!project.folder, hide => $!profile.secrets);
    my @checks = %went.sort(*.key).map({ %( id => "promise:{.key}", outcome => .value ) });
    my $seen   = $!project.binding($name);
    my @tests  = %went.keys.sort.map({ |$!project.tests-naming($_) }).unique.map({ %( file => $_, sha256 => digest-of-file($!project.folder.add($_)) ) });
    my $report = self!report($name, $record, $use, %( schema => 'srcpans.report/1', checks => @checks.Array ), @checks,
        suite => self!keep-value(@tests), runtime => runtime-here(%binding<provider><language>),
        observed_binding_sha256 => digest-of($seen), observed_provider_sha256 => digest-of-bytes(record-bytes(provider-record($seen<provider>))));
    %( use-report => $report, use-checks => @checks );
}

#| Take back something this profile said before.
method withdraw(%claim, Str $why --> Str) {
    self.sign('withdrawal', %claim<name>, %claim<sha256>, %( reason_code => $why, effective_at => DateTime.now(:0timezone).truncated-to('second').Str ));
}
