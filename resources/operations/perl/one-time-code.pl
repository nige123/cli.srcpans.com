# Copyright Nige Ltd. Author: Nigel Hamilton.
use Digest::SHA qw(hmac_sha1);

sub ($secret, $time) {
    my $digest = hmac_sha1(pack('Q>', int($time / 30)), $secret);
    my $start  = ord(substr $digest, -1) & 15;
    my $number = unpack('N', substr $digest, $start, 4) & 0x7fffffff;
    return sprintf '%06d', $number % 1_000_000;
};
