# Copyright Nige Ltd. Author: Nigel Hamilton.
use Digest::SHA qw(sha256_hex);
use Encode qw(encode);

sub ($content) { return sha256_hex(encode('UTF-8', $content)) };
