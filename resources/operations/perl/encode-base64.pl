# Copyright Nige Ltd. Author: Nigel Hamilton.
use Encode qw(encode);
use MIME::Base64 qw(encode_base64);

sub ($text) { return encode_base64(encode('UTF-8', $text), '') };
