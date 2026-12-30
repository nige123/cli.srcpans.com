# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($digits) {
    die "INVALID_DIGITS: a barcode has twelve digits before its last\n" unless $digits =~ /\A[0-9]{12}\z/;
    my ($sum, $weight) = (0, 1);
    for my $digit (split //, $digits) { $sum += $digit * $weight; $weight = 4 - $weight }
    return '' . (10 - $sum % 10) % 10;
};
