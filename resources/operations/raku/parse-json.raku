# Copyright Nige Ltd. Author: Nigel Hamilton.
use JSON::Fast;

sub run($text) {
    my $value = try from-json($text);
    die "INVALID_JSON: $!.message.lines[0]" if $!;
    $value;
}
