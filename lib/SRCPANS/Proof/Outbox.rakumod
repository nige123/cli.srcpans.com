# Copyright Nige Ltd. Author: Nigel Hamilton.
# Signed statements on their way to the organisation's own registry.  Each
# goes only after a person agreed to exactly what was shown, for exactly that
# address, and can be stopped until it has gone.  An answer says it arrived.
# It never says that anybody checked it, or that the software is good.
#
#     outbox/KEY.json     one statement for one address, and how it stands
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Proof::Disclosure;
use SRCPANS::Signing::Base64;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Proof::Outbox;

has Str $.destination is required;
has $.registry;                 # what sends one; not needed to look or to stop

my constant SCHEMA = 'srcpans.outbox/1';

#| What would go: each statement, what it tells, and the records beside it.
#| `agree` is the digest of all of that and where it goes, so a yes to one
#| thing is never a yes to another.
method proposed($book --> Hash) {
    my @each   = what-would-leave($book).grep({ $book.claim(.<sha256>)<finding> eq 'valid_trusted' }).map({ self!one-proposed($book, $_) });
    my $agree  = digest-of(%( :$!destination, going => @each.map({ %( |(.<bundle records>:p) ) }).Array ));
    %( :$!destination, :$agree, statements => @each.Array );
}

#| A statement about a project goes without its records: they hold its lock,
#| and its own reasons.
method !one-proposed($book, %told --> Hash) {
    my %statement = $book.claim(%told<sha256>);
    my @records   = %told<stays> ?? () !! records-named-by(%statement).grep({ $book.pack.object($_).defined });
    %( |(%told<kind sha256 signer names>:p), bundle => %statement<bundle_sha256>, private => %told<stays>, records => @records.sort.Array );
}

sub records-named-by(%statement --> List) {
    my @named = %statement<predicate>.pairs.grep({ .key.ends-with('_sha256') and not .key.contains('statement') and .key ne 'claim_sha256' }).map(*.value);
    (%statement<subject>, |@named).unique.List;
}

#| Put in line what was agreed to, and nothing if it is not what was shown.
method agree-to($book, Str $agreed) {
    my %now = self.proposed($book);
    stop-with('STALE_REVIEW', phrase('sending.not-what-was-shown'), agree => %now<agree>) unless %now<agree> eq $agreed;
    self!put-in-line($book, $_) for %now<statements>.list;
}

#| Once in line, it is not put there twice.  One that was stopped or turned
#| away goes in again only because somebody agreed again.
method !put-in-line($book, %one) {
    my $key  = digest-of(%( :$!destination, bundle => %one<bundle> ));
    my $kept = kept($key);
    return if $kept.defined and $kept<state> eq any(<waiting received>);
    keep(%(
        schema  => SCHEMA, :$key, :$!destination, |(%one<kind sha256 bundle records>:p),
        text    => $book.pack.bundles{%one<bundle>}.decode('utf-8'),
        objects => %one<records>.map({ to-base64($book.pack.object($_)) }).Array,
        state   => 'waiting', agreed_at => DateTime.now(:0timezone).truncated-to('second').Str, tries => 0,
    ));
}

#| Send what waits for this address.  Each is read again just before it
#| goes, so that one stopped a moment ago stays.
method deliver() {
    for in-line().grep({ .<state> eq 'waiting' and .<destination> eq $!destination }) -> %seen {
        my $now = kept(%seen<key>);
        next unless $now.defined and $now<state> eq 'waiting';
        keep(%( |$now, tries => $now<tries> + 1, |self!sent($now) ));
    }
}

#| No answer leaves it waiting.  A refusal does not: asking again would only
#| be refused again.
method !sent(%one --> Hash) {
    my %answer = $!registry.ask('/v1/evidence', %( schema => 'srcpans.evidence-offer/1', bundle => %one<text>, objects => %one<objects> ));
    return %( why => phrase('sending.other-receipt') ) unless (%answer<receipt><digest> // '') eq %one<bundle>;
    return %( state => 'received', receipt => %( |(%answer<receipt><id at>:p) ), why => Nil );
    CATCH {
        when X::SRCPANS { return %( why => .message, |(state => 'refused' unless .code eq any(<SOURCE_UNAVAILABLE INTERNAL_ERROR>)) ) }
    }
}

#| What has not gone yet, and now will not.
sub stop-sending(--> Int) is export {
    my @waiting = in-line().grep(*<state> eq 'waiting');
    keep(%( |$_, state => 'stopped' )) for @waiting;
    +@waiting;
}

sub in-line(--> List) is export {
    private-folder('outbox').dir(test => / '.json' $ /).map({ read-json-file($_) }).sort({ .<agreed_at>, .<key> }).List;
}

sub kept(Str $key) {
    my $file = private-folder('outbox').add("$key.json");
    $file.f ?? read-json-file($file) !! Nil;
}

sub keep(%one) { write-json(private-folder('outbox').add("%one<key>.json"), %one) }
