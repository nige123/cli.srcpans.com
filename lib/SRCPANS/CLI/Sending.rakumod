# Copyright Nige Ltd. Author: Nigel Hamilton.
# The commands that carry signed evidence to an organisation's own registry,
# and bring back what it holds about a promise.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Proof::Book;
use SRCPANS::Proof::Outbox;
use SRCPANS::Proof::Pack;
use SRCPANS::Registry;
use SRCPANS::Signing::Base64;
use SRCPANS::Signing::Trust;
use SRCPANS::Words::Dictionary;

unit role SRCPANS::CLI::Sending;

sub outcome(Str $code, Str $message, Bool :$ok = True, *%more --> Hash) {
    %( schema => 'srcpans.result/1', :$ok, :$code, :$message, project_changed => False, |%more );
}

method !registry-to-use(--> SRCPANS::Registry) {
    stop-with('INVALID_ARGUMENT', phrase('registry.offline')) if self.asked.flag('offline');
    SRCPANS::Registry.wanted;
}

#| With a folder: what would go, or with --agree, that it may.  With none:
#| try again with what waits.
method send-evidence() {
    my $registry = self!registry-to-use;
    my $outbox   = SRCPANS::Proof::Outbox.new(destination => $registry.address, :$registry);
    my $folder   = self.asked.words[1];
    return self!what-would-go($outbox, $folder) if $folder.defined and not self.asked.flag('agree');
    $outbox.agree-to(self!book-of($folder), self.asked.flag('agree')) if $folder.defined;
    return outcome('NO_ALERTS', phrase('sending.nothing-waits'), sent => False) unless in-line().first({ .<state> eq 'waiting' and .<destination> eq $registry.address });
    $outbox.deliver;
    how-it-went($registry.address);
}

method !book-of(Str $folder --> SRCPANS::Proof::Book) {
    my $trust = SRCPANS::Signing::Trust.load(project => (self.asked.flag('project') // $*CWD).IO);
    SRCPANS::Proof::Book.new(pack => SRCPANS::Proof::Pack.read-from($folder.IO), :$trust);
}

method !what-would-go($outbox, Str $folder --> Hash) {
    my %would = $outbox.proposed(self!book-of($folder));
    stop-with('EVIDENCE_MISSING', phrase('proof.pack-is-empty')) unless %would<statements>;
    outcome('SHOWN', phrase('sending.would-go', count => +%would<statements>, destination => $outbox.destination), sent => False, :$folder, would_go => %would);
}

sub how-it-went(Str $destination --> Hash) {
    my @here    = in-line().grep(*<destination> eq $destination);
    my @waiting = @here.grep(*<state> eq 'waiting');
    my @refused = @here.grep(*<state> eq 'refused');
    my %facts   = sent => so(@here.first(*<state> eq 'received')), outbox => in-brief(@here);
    return outcome('SOURCE_UNAVAILABLE', phrase('sending.some-wait', waiting => +@waiting, why => @waiting[0]<why>), :!ok, |%facts) if @waiting;
    return outcome('NOT_ALLOWED', phrase('sending.some-refused', refused => +@refused, why => @refused[0]<why>), :!ok, |%facts) if @refused;
    outcome('REPORTED', phrase('sending.received', count => +@here.grep(*<state> eq 'received'), :$destination), |%facts);
}

sub in-brief(@items --> Array) {
    @items.map({ %( |(.<key kind bundle destination state agreed_at tries>:p), receipt => .<receipt>, why => .<why> ) }).Array;
}

method waiting-evidence() {
    my @here  = in-line();
    my &count = -> $state { +@here.grep(*<state> eq $state) };
    my $words = phrase('sending.in-line', waiting => count('waiting'), received => count('received'), refused => count('refused'), stopped => count('stopped'));
    outcome('SHOWN', $words, outbox => in-brief(@here));
}

method stop-evidence() { outcome('SHOWN', phrase('sending.stopped', count => stop-sending()), outbox => in-brief(in-line())) }

#| Everything the registry has about a promise that this credential may see.
#| It is measured as it arrives, and judged later, by the list on this machine.
method fetch-evidence() {
    my $promise = self.asked.words[1] // stop-with('INVALID_ARGUMENT', phrase('proof.which-promise'));
    stop-with('INVALID_ARGUMENT', phrase('proof.which-promise')) unless $promise ~~ / ^ <[a..z 0..9 . -]>+ $ /;
    my $registry = self!registry-to-use;
    my $kept     = kept-pack();
    my @new      = $registry.ask("/v1/evidence?promise=$promise")<evidence>.map(*<digest>).grep({ not $kept.bundles{$_} });
    take-one($registry, $kept, $_) for @new;
    $kept.write-to(kept-pack-folder()) if @new;
    outcome('SHOWN', phrase(@new ?? 'sending.fetched' !! 'sending.fetched-none', :$promise, new => +@new), fetched => +@new, :$promise);
}

sub take-one($registry, $kept, $digest) {
    stop-with('EVIDENCE_INVALID', phrase('sending.altered')) unless $digest ~~ Str and $digest ~~ / ^ <[0..9 a..f]> ** 64 $ /;
    my %one = $registry.ask("/v1/evidence/$digest");
    stop-with('EVIDENCE_INVALID', phrase('sending.altered')) unless %one<bundle> ~~ Str and $kept.add-bundle(%one<bundle>) eq $digest;
    $kept.add-object(from-base64($_, what => phrase('signing.an-object'))) for %one<objects>.list;
}
