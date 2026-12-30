# Copyright Nige Ltd. Author: Nigel Hamilton.
use Digest::SHA256::Native;

sub run($content) { sha256-hex($content) }
