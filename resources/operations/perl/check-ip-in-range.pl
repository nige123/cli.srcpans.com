# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($address, $range) {
    my ($network, $bits) = split m{/}, $range;
    my $rest = 32 - $bits;
    return as_number($address) >> $rest == as_number($network) >> $rest ? JSON::PP::true : JSON::PP::false;
};

sub as_number ($address) {
    my @parts = $address =~ /^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/;
    die "INVALID_ADDRESS: $address is not an address\n" if !@parts or grep { $_ > 255 } @parts;
    return unpack 'N', pack 'C4', @parts;
}
