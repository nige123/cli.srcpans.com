# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($address) {
    my @parts = $address =~ m{^([a-z]+)://([^/:?#\s]+)(?::(\d+))?([^?#\s]*)(?:\?([^#\s]*))?(?:#(\S*))?$}
        or die "INVALID_ADDRESS: that is not a web address\n";
    my %found;
    @found{qw(scheme host port path query fragment)} = map { $_ // '' } @parts;
    return \%found;
};
