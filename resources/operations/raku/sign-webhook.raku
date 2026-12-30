# Copyright Nige Ltd. Author: Nigel Hamilton.
use Digest::HMAC;
use Digest::SHA256::Native;

sub run($secret, $message) { hmac-hex($secret, $message, &sha256) }
