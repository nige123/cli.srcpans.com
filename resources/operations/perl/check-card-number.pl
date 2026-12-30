# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($number) {
    my @digits = reverse split //, $number =~ tr/ //dr;
    return JSON::PP::false if !@digits or grep { !/[0-9]/ } @digits;
    my $sum = 0;
    for my $place (0 .. $#digits) {
        my $worth = $digits[$place] * ($place % 2 ? 2 : 1);
        $sum += $worth > 9 ? $worth - 9 : $worth;
    }
    return $sum % 10 == 0 ? JSON::PP::true : JSON::PP::false;
};
