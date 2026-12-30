# Copyright Nige Ltd. Author: Nigel Hamilton.
use JSON::Fast;

sub run($text) {
    $text.lines.pairs.grep(*.value.trim).map({ value-of(.value, .key + 1) }).Array;
}

sub value-of(Str $line, Int $number) {
    my $value = try from-json($line);
    $! ?? die("INVALID_JSON: line $number is not JSON") !! $value;
}
