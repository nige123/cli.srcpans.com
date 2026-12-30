# Copyright Nige Ltd. Author: Nigel Hamilton.
# Reading and writing documents nobody can quietly bend: strict JSON, one
# canonical spelling, a digest of it, and writes that happen whole or not at all.
use v6.d;
use JSON::Fast;
use Digest::SHA256::Native;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Document;

sub digest-of-text(Str $text --> Str) is export { sha256-hex($text) }

sub digest-of-file(IO() $file --> Str) is export { sha256-hex($file.slurp(:bin)) }

#| The one spelling of a value: keys sorted, no spare space.
sub canonical($value --> Str) is export {
    to-json($value, :!pretty, :sorted-keys);
}

sub digest-of($value --> Str) is export { digest-of-text(canonical($value)) }

sub pretty-json($value --> Str) is export { to-json($value, :pretty, :sorted-keys) }

#| Read untrusted JSON.  A document that says a key twice, nests without
#| end or is too large is refused before anything reads its meaning.
sub read-json(Str $text, Str :$what = 'this document') is export {
    refuse($what, phrase('checks.it-is-too-large')) if $text.encode.bytes > MAX-DOCUMENT-BYTES;

    my $keys-written = check-shape($text, $what);
    my $value = try from-json($text);
    refuse($what, phrase('checks.it-is-not-json')) if $!;
    refuse($what, phrase('checks.it-says-the-same-key')) if keys-in($value) != $keys-written;
    $value;
}

sub read-json-file(IO() $file) is export {
    refuse($file.basename, phrase('checks.there-is-no-such-file')) unless $file.f;
    refuse($file.basename, phrase('checks.it-is-too-large')) if $file.s > MAX-DOCUMENT-BYTES;
    my $text = try $file.slurp;
    refuse($file.basename, phrase('checks.it-is-not-utf-8')) without $text;
    read-json($text, what => $file.basename);
}

#| Write beside the file, then move it into place: a reader sees the old
#| document or the new one, never half of either.
sub write-whole(IO() $file, Str $text) is export {
    $file.parent.mkdir;
    my $beside = $file.parent.add(".{$file.basename}.{$*PID}.{(^1_000_000_000).pick}");
    LEAVE { try $beside.unlink if $beside.e }
    $beside.spurt($text);
    $beside.rename($file);
}

sub write-json(IO() $file, $value) is export {
    write-whole($file, pretty-json($value) ~ "\n");
}

sub refuse(Str $what, Str $why) {
    stop-with('INVALID_DOCUMENT', phrase('checks.cannot-be-used', :$what, :$why));
}

#| Walk the marks of a document once: how deep it goes, and how many keys
#| it writes.  A string followed by a colon is always a key.
sub check-shape(Str $text, Str $what --> Int) {
    my $depth = 0;
    my $keys  = 0;
    for $text.comb(/ '"' [ <-["\\]>+ | '\\' . ]* '"' [ \s* ':' ]? | <[\[\]{}]> /) -> $mark {
        given $mark {
            when '{' | '['            { refuse($what, phrase('checks.it-nests-too-deeply')) if ++$depth > MAX-NESTING }
            when '}' | ']'            { $depth-- }
            when *.ends-with(':')     { $keys++ }
        }
    }
    $keys;
}

multi keys-in(Associative $value --> Int) { $value.elems + $value.values.map({ keys-in($_) }).sum }
multi keys-in(Positional $value --> Int)  { $value.map({ keys-in($_) }).sum.Int }
multi keys-in($ --> Int)                  { 0 }
