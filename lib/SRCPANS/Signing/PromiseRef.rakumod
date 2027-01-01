# Copyright Nige Ltd. Author: Nigel Hamilton.
# Exactly which promise is meant: who made it, its whole name, its wording
# and the file it stands in.  Every part comes from the official iz4 tool.
# Change a word of the file and it is another reference.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Failure;
use SRCPANS::Project::Intent;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Signing::PromiseRef;

my constant PROFILE = 'iz4-card/1';
my constant RULE    = 'iz4-invariant/5';        # how iz4 works out the digest of one promise's words

#| iz4's own digest of each foundation it has released, by what iz4 discover
#| says of its parts.  A foundation that is not here is not guessed at.
my constant %FOUNDATIONS = %(
    'b25cbddc4dbd2ffbfcefc593ef66a0649e22465d36897bf4e7bccbd4d4ee0799' => '7c704e757f80df39ebca60a386b8aefdd88d0d42af93daccb514562f076e5508',
);

#| One of the promises in an IZ4 that iz4 has read.
sub promise-ref(%intent, Str $id --> Hash) is export {
    my $promise = promise-named(%intent, $id) // stop-with('PROMISE_REQUIRED', phrase('signing.no-such-promise', :$id));
    %(
        authority       => %intent<namespace>,
        invariant_id    => $id,
        revision        => revision-in-words($promise<digest>),
        document_sha256 => %intent<sha256>,
        foundation      => foundation-of(%intent),
        profile         => PROFILE,
    );
}

sub revision-in-words(Str $digest --> Str) is export { "{RULE}:$digest" }

#| The foundation this IZ4 stands on, by iz4's own digest of it.
sub foundation-of(%intent --> Str) is export {
    my @lines = %intent<invariants>.grep(*<foundation>).sort(*<foundation_order>).map({ "{.<id>} {.<digest>}\n" });
    my $digest = %FOUNDATIONS{digest-of-text(@lines.join)} // stop-with('UNSUPPORTED_CONTRACT', phrase('signing.another-foundation'));
    "iz4.you/foundation sha256:$digest";
}

#| The same promise, in the same words, in the same file.
sub is-the-same-promise(%a, %b --> Bool) is export { canonical(%a) eq canonical(%b) }
