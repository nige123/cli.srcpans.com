# Copyright Nige Ltd. Author: Nigel Hamilton.
# Under Raku++ only: the same sha256-hex, from the compiler itself. Rakudo
# never looks in this folder and uses the distribution of this name.
unit module Digest::SHA256::Native;
use Data::Native;

multi sub sha256-hex(Str $text --> Str) is export { Data::Native::sha256-hex($text.encode).lc }
multi sub sha256-hex(Blob $bytes --> Str) is export { Data::Native::sha256-hex($bytes).lc }
