# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($address, $range) {
    my ($network, $bits) = $range.split('/');
    my $rest = 32 - $bits;
    as-number($address) +> $rest == as-number($network) +> $rest;
}

sub as-number(Str $address --> Int) {
    my @parts = $address.split('.');
    my $fits  = (@parts == 4 and not @parts.first({ $_ !~~ / ^ \d ** 1..3 $ / or $_ > 255 }));
    die "INVALID_ADDRESS: $address is not an address" unless $fits;
    :256[@parts.map(*.Int)];
}
