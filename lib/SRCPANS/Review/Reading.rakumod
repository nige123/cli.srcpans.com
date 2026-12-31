# Copyright Nige Ltd. Author: Nigel Hamilton.
# A project's own manifest.  A lock can be far larger than any document
# srcpans writes, so it has its own limit.
use v6.d;
use JSON::Fast;
use SRCPANS::Failure;
use SRCPANS::Settings;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Review::Reading;

sub read-manifest(IO::Path $file --> Hash) is export {
    my $name = $file.basename;
    stop-with('INVALID_DOCUMENT', phrase('review.too-large', :$name)) if $file.s > REVIEW-LARGEST-LOCK;
    my $value = try from-json($file.slurp);
    stop-with('INVALID_DOCUMENT', phrase('review.not-json', :$name)) unless $value ~~ Associative;
    $value.hash;
}
