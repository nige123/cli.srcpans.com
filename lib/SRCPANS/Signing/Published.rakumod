# Copyright Nige Ltd. Author: Nigel Hamilton.
# The promise a published recipe makes, as an exact reference.  The index
# keeps its words; this small list beside it keeps the rest of the reference,
# so that an older srcpans can still read the index.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Signing::PromiseRef;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Signing::Published;

constant REFERENCES is export = 'srcpans.promise-refs/1';

#| Only the reference to the very file and words in the index will do.
sub published-promise(%recipe, :%kept = kept-references() --> Hash) is export {
    my $ref = %kept<references>{%recipe<slug>};
    my $is-it = ($ref.defined and $ref<invariant_id> eq %recipe<promise><id> and $ref<revision> eq revision-in-words(%recipe<promise><digest>) and $ref<document_sha256> eq %recipe<promise><sha256>);
    stop-with('UNASSESSED', phrase('signing.no-reference', recipe => %recipe<slug>)) unless $is-it;
    $ref;
}

sub kept-references(--> Hash) {
    my %kept = read-json(%?RESOURCES<promise-refs.json>.IO.slurp, what => phrase('signing.the-references'));
    stop-with('UNSUPPORTED_CONTRACT', phrase('signing.no-reference', recipe => 'any')) unless %kept<schema> eq REFERENCES;
    %kept;
}
