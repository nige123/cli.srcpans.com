# Copyright Nige Ltd. Author: Nigel Hamilton.
# The offline index, signed.  Where the trust list names somebody who signs
# the catalogue, a new index takes the old one's place only if they signed
# it, it is in date, and it is not an older one sent again.  Until then the
# one kept here stays, whole.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Signing::Judge;
use SRCPANS::Signing::Statement;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Signing::Snapshot;

constant CATALOGUE is export = 'srcpans.com';      # the name a signer of the public index must cover

#| The statement to sign for an index.  A later one has a higher number.
sub snapshot-bytes(%index, Int :$number!, DateTime :$made = DateTime.now(:0timezone) --> Blob) is export {
    my $at = $made.utc.truncated-to('second');
    statement-bytes('catalogue', 'index.json', digest-of(%index), %(
        index_schema => %index<schema>,
        revision     => %index<revision>,
        number       => $number,
        made_at      => $at.Str,
        good_until   => $at.later(days => SNAPSHOT-DAYS).Str,
    ));
}

#| What was last taken in under a signature, or nothing.
sub kept-snapshot() is export {
    my $file = srcpans-home.add('index/signed.json');
    $file.f ?? read-json-file($file) !! Nil;
}

sub keep-snapshot(%snapshot) is export { write-json(private-folder('index').add('signed.json'), %snapshot) }

#| What the signature says of an index, or a stop with the reason it may not
#| be used.  Call it before anything is replaced.
sub checked-snapshot(%index, Str $bundle, :$trust!, :$last = kept-snapshot(), DateTime :$now = DateTime.now(:0timezone) --> Hash) is export {
    my $judge  = SRCPANS::Signing::Judge.new(:$trust);
    my %judged = $judge.judged($bundle.encode);
    %judged    = $judge.weighed(%judged, CATALOGUE) if %judged<finding> eq 'valid_trusted';
    refuse('UNASSESSED', 'signing.index-not-looked-at', why => %judged<why>)     if %judged<finding> eq 'unavailable' | 'unsupported';
    refuse('EVIDENCE_INVALID', 'signing.index-not-signed', why => %judged<why>)   if %judged<finding> eq 'invalid';
    refuse('EVIDENCE_UNTRUSTED', 'signing.index-not-signed', why => %judged<why>) unless %judged<finding> eq 'valid_trusted';

    my %said = %judged<statement><predicate>;
    refuse('EVIDENCE_INVALID', 'signing.index-is-another') unless %judged<statement><kind> eq 'catalogue' and %judged<statement><subject> eq digest-of(%index);
    refuse('EVIDENCE_INVALID', 'signing.index-is-another') unless %said<revision> eq %index<revision> and %said<index_schema> eq %index<schema>;
    refuse('EVIDENCE_UNTRUSTED', 'signing.index-out-of-date', until => %said<good_until>) if DateTime.new(%said<good_until>) < $now;
    refuse('EVIDENCE_UNTRUSTED', 'signing.index-goes-back', file => srcpans-home.add('index/signed.json')) if $last.defined and goes-back(%said, $last);
    %( |%said, signer => %judged<signer>, signature => 'valid_trusted' );
}

#| An older number, or the same number on something else.
sub goes-back(%said, %last --> Bool) {
    return True if %said<number> < %last<number>;
    %said<number> == %last<number> and %said<revision> ne %last<revision>;
}

sub refuse(Str $code, Str $key, *%with) { stop-with($code, phrase($key, |%with)) }
