# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: sign-webhook
sub run($secret, $message, $signature) {
    my $expected = operation('sign-webhook')($secret, $message);
    return False unless $signature.chars == $expected.chars;
    0 == [+|] $signature.ords Z+^ $expected.ords;         # looks at every letter, right or wrong
}
