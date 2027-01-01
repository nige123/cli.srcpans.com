# Copyright Nige Ltd. Author: Nigel Hamilton.
# Base64, read strictly: one spelling of each value and no other.  Raku has
# none of its own.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Signing::Base64;

my constant @LETTERS = |('A'..'Z'), |('a'..'z'), |('0'..'9'), '+', '/';
my constant %VALUES  = @LETTERS.antipairs.hash;

sub to-base64(Blob $bytes --> Str) is export {
    $bytes.list.rotor(3, :partial).map({ letters-for($_) }).join;
}

sub letters-for(@three --> Str) {
    my $number = (@three[0] +< 16) +| ((@three[1] // 0) +< 8) +| (@three[2] // 0);
    my @four   = (18, 12, 6, 0).map({ @LETTERS[($number +> $_) +& 63] });
    @four.head(@three + 1).join ~ '=' x (3 - @three);
}

sub from-base64(Str $text, Str :$what! --> Blob) is export {
    my $bytes = $text ~~ / ^ <[A..Z a..z 0..9 + /]>* '=' ** 0..2 $ / && $text.chars %% 4 ?? bytes-in($text) !! Nil;
    stop-with('INVALID_DOCUMENT', phrase('signing.not-base64', :$what)) without $bytes;
    stop-with('INVALID_DOCUMENT', phrase('signing.not-base64', :$what)) unless to-base64($bytes) eq $text;
    $bytes;
}

sub bytes-in(Str $text --> Blob) {
    my $missing = $text.comb('=').elems;
    my @bytes   = $text.trans('=' => 'A').comb(4).map(-> $four {
        my $number = $four.comb.reduce(-> $so-far, $letter { $so-far ~~ Int ?? $so-far * 64 + %VALUES{$letter} !! %VALUES{$so-far} * 64 + %VALUES{$letter} });
        |($number +> 16, ($number +> 8) +& 255, $number +& 255);
    });
    Blob.new(@bytes.head(@bytes - $missing));
}
