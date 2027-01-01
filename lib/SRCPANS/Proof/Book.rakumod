# Copyright Nige Ltd. Author: Nigel Hamilton.
# Reads signed statements in both directions: from a promise to the software
# that keeps it and the projects that rely on it, and back.  It is worked out
# afresh from the statements each time, so the order they came in, and how
# often, changes nothing.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Signing::PromiseRef;
use SRCPANS::Signing::Judge;
use SRCPANS::Signing::Trust;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Proof::Book;

has $.pack is required;
has SRCPANS::Signing::Trust $.trust is required;
has DateTime $.now = DateTime.now(:0timezone);
has $!judge;
has %!read;          # statement digest => what it says and is worth
has @.refused;       # bundles that could not be used, each with why

#| A mapping that can carry a pass.  The others only say that two promises
#| have something to do with each other.
my constant CARRIES = <exact local_stronger local_subset>;

submethod TWEAK() {
    $!judge = SRCPANS::Signing::Judge.new(:$!trust);
    my @judged = $!pack.bundles.sort(*.key).map({ $!judge.judged(.value) });
    my %said   = @judged.grep(*<statement>).map({ .<statement><sha256> => .<statement> });
    self!take-in($_, %said) for @judged;
}

#| One statement counts once, however many bundles carry it; the best of them
#| speaks for it.
method !take-in(%judged, %said) {
    my $about = about-what(%judged<statement>, %said);
    my %worth = %judged<finding> eq 'valid_trusted' ?? self!weighed(%judged, $about) !! %judged;
    return @!refused.push(%worth) unless %worth<statement>;
    my $id = %worth<statement><sha256>;
    return if %!read{$id} and %!read{$id}<finding> eq 'valid_trusted';
    %!read{$id} = %( |%worth<statement>, |(%worth<finding reason why signer bundle_sha256>:p), about => $about<name> // '' );
}

method !weighed(%judged, $about --> Hash) {
    return %( |%judged, finding => 'unavailable', reason => 'CLAIM_NOT_HERE', why => phrase('signing.reason-claim-not-here') ) without $about;
    $!judge.weighed(%judged, $about<name>, as => $about<as>);
}

#| Whose business a statement is, which decides whose word counts.  A report
#| and a withdrawal are about what another statement is about.
sub about-what($statement, %said) {
    return Nil without $statement;
    my %p = $statement<predicate>;
    given $statement<kind> {
        when 'promise'        { %( name => %p<promise><authority>, as => $_ ) }
        when 'implementation' { %( name => %p<software>, as => $_ ) }
        when 'reliance'       { %( name => %p<consumer>, as => $_ ) }
        when 'release'        { %( name => %p<recipe>, as => $_ ) }
        when 'verification'   { %( name => .<name>, as => 'verification' ) with about-what(%said{%p<claim_sha256>}, %said) }
        when 'withdrawal'     { about-what(%said{$statement<subject>}, %said) }
    }
}

method statements(--> List) { %!read.values.sort({ .<kind>, .<sha256> }).List }
method !of(Str $kind --> List) { self.statements.grep(*<kind> eq $kind).List }
method !trusted(Str $kind --> List) { self!of($kind).grep(*<finding> eq 'valid_trusted').List }

#| A claim its own maker took back stays taken back, whichever came first.
method !is-withdrawn(Str $claim --> Bool) {
    so self!trusted('withdrawal').first({ .<subject> eq $claim and DateTime.new(.<predicate><effective_at>) <= $!now });
}

#| Everything known of who keeps a promise and who relies on it.
method uses-of(Str $promise, Str :$revision --> Hash) {
    my &is-it = -> %ref { %ref<invariant_id> eq $promise and (not $revision.defined or %ref<revision> eq $revision) };
    %(
        :$promise,
        |(:$revision with $revision),
        declared        => self!of('promise').grep({ is-it(.<predicate><promise>) }).map({ %( |(.<finding signer why>:p), |.<predicate><promise> ) }).Array,
        implementations => self!of('implementation').grep({ is-it(.<predicate><promise>) }).map({ self.implementation($_) }).Array,
        consumers       => self!of('reliance').grep({ is-it(.<predicate><required_promise>) or is-it(.<predicate><local_promise>) }).map({ self.consumer($_) }).Array,
    );
}

method claim(Str $digest) { %!read{$digest} }

method implementation(%claim --> Hash) is export {
    my %p = %claim<predicate>;
    %( |(%p<software revision target promise>:p), claim => %claim<sha256>, provider => %claim<subject>, signer => %claim<signer>, |self!standing(%claim, 'implementation') );
}

method consumer(%claim --> Hash) {
    my %p = %claim<predicate>;
    my $software = %!read{%p<implementation_statement_sha256>};
    %(
        |(%p<consumer revision mapping local_promise required_promise>:p), claim => %claim<sha256>, provider => %p<provider_sha256>, signer => %claim<signer>,
        |(software => $software<predicate><software>, target => $software<predicate><target> with $software),
        |self!standing-of-use(%claim, $software),
    );
}

#| { standing, why, checks, checked_at }.  standing is evidenced, failed,
#| declared, stale, withdrawn or held.
method !standing(%claim, Str $kind --> Hash) {
    return standing('held', %claim<why>) unless %claim<finding> eq 'valid_trusted';
    return standing('withdrawn', phrase('proof.withdrawn')) if self!is-withdrawn(%claim<sha256>);
    my @reports = self!trusted('verification').grep({ .<predicate><claim_sha256> eq %claim<sha256> and .<subject> eq %claim<subject> });
    return standing('declared', phrase('proof.declared')) unless @reports;
    self!what-the-latest-says(@reports, $kind, %claim<about>);
}

#| The newest report decides, so a pass that arrives late cannot hide a
#| failure that came after it.  Two at one moment that disagree decide nothing.
method !what-the-latest-says(@reports, Str $kind, Str $about --> Hash) {
    my $latest = @reports.map(*<predicate><finished_at>).max;
    my @last   = @reports.grep(*<predicate><finished_at> eq $latest);
    my %facts  = checked_at => $latest, checks => @last[0]<predicate><checks>, suite => @last[0]<predicate><suite_sha256>, limitations => @last[0]<predicate><limitations>;
    my @faults = @last.map({ self!fault-in(.<predicate>, $kind, $about) // '' });
    return %( |standing('held', phrase('proof.reports-disagree')), |%facts ) if @faults.unique.elems > 1;
    return %( |standing('failed', @faults[0]), |%facts ) if @faults[0];
    return %( |standing('held', phrase('proof.unknown-suite')), |%facts ) unless $!trust.takes-suite(%facts<suite>);
    return %( |standing('stale', phrase('proof.stale', days => $!trust.fresh-for)), |%facts ) if DateTime.new($latest) < $!now.earlier(days => $!trust.fresh-for);
    return %( |standing('held', phrase('proof.from-the-future')), |%facts ) if DateTime.new($latest) > $!now.later(:5minutes);
    %( |standing('evidenced', phrase('proof.evidenced')), |%facts );
}

#| What a report fails on.  A check that is missing, skipped or broke down is
#| as much a fault as one that failed: which ones are needed is decided here.
method !fault-in(%report, Str $kind, Str $about) {
    my %went   = %report<checks>.map({ .<id> => .<outcome> });
    my $failed = %went.sort(*.key).first(*.value eq 'failed');
    return phrase('proof.a-check-failed', check => $failed.key) with $failed;
    my $unmet  = $!trust.needed-for($kind, $about).first({ (%went{$_} // '') ne 'passed' });
    return phrase('proof.a-check-missing', check => $unmet) with $unmet;
    %went ?? Nil !! phrase('proof.no-checks');
}

#| A project's use holds only while every link behind it does.
method !standing-of-use(%claim, $software --> Hash) {
    my %own = self!standing(%claim, 'reliance');
    return %own unless %own<standing> eq 'evidenced';
    my $broken = self!broken-link(%claim<predicate>, $software) // self!what-was-not-seen(%claim);
    return %( |%own, |standing('held', $broken) ) with $broken;
    my %theirs = self!standing($software, 'implementation');
    return %own if %theirs<standing> eq 'evidenced';
    %( |%own, |standing(%theirs<standing> eq 'withdrawn' ?? 'provider_withdrawn' !! 'held', phrase('proof.its-software', why => %theirs<why>)) );
}

method !broken-link(%p, $software) {
    return phrase('proof.software-not-here') without $software;
    return phrase('proof.other-software')    unless $software<kind> eq 'implementation' and $software<subject> eq %p<provider_sha256>;
    return phrase('proof.other-promise')     unless is-the-same-promise($software<predicate><promise>, %p<required_promise>);
    return phrase('proof.mapping', mapping => %p<mapping>) unless %p<mapping> eq any(CARRIES);
    Nil;
}

#| The project's own promise has to have been tested, and the build has to
#| have seen the lock and the software it claims to use.
method !what-was-not-seen(%claim) {
    my $latest = self!trusted('verification').grep(*<predicate><claim_sha256> eq %claim<sha256>).max(*<predicate><finished_at>)<predicate>;
    my $own    = "promise:{%claim<predicate><local_promise><invariant_id>}";
    return phrase('proof.own-promise-untested') unless $latest<checks>.first({ .<id> eq $own and .<outcome> eq 'passed' });
    my $saw-it = (($latest<observed_binding_sha256> // '') eq %claim<predicate><binding_sha256> and ($latest<observed_provider_sha256> // '') eq %claim<predicate><provider_sha256>);
    $saw-it ?? Nil !! phrase('proof.not-seen');
}

sub standing(Str $standing, $why --> Hash) { %( :$standing, :$why ) }
