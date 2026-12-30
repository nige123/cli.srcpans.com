# Copyright Nige Ltd. Author: Nigel Hamilton.
use Digest::SHA qw(hmac_sha256_hex);
use Encode qw(encode);

sub ($secret, $message) { return hmac_sha256_hex(encode('UTF-8', $message), encode('UTF-8', $secret)) };
