# Copyright Nige Ltd. Author: Nigel Hamilton.
use Encode qw(decode);
use MIME::Base64 qw(decode_base64);

sub ($text) {
    my $fits = $text =~ m{\A[A-Za-z0-9+/]*={0,2}\z} && length($text) % 4 == 0;
    die "INVALID_BASE64: that is not Base64\n" unless $fits;
    return decode('UTF-8', decode_base64($text), 1);
};
