# Copyright Nige Ltd. Author: Nigel Hamilton.
use JSON::PP;

sub ($text) {
    my $json   = JSON::PP->new->allow_nonref;
    my $number = 0;
    my @values;
    for my $line (split /\n/, $text) {
        $number++;
        next unless $line =~ /\S/;
        push @values, eval { [$json->decode($line)] } // die "INVALID_JSON: line $number is not JSON\n";
    }
    return [map { $_->[0] } @values];
};
