# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) {
    my @parts = do given $text.trim {
        when / ^ (\d ** 4) '-' (\d\d) '-' (\d\d) $ / { $0, $1, $2 }
        when / ^ (\d\d) '/' (\d\d) '/' (\d ** 4) $ / { $2, $1, $0 }
    }
    my $date = try Date.new(|@parts.map(*.Int));
    ($date // die 'INVALID_DATE: there is no such day').Str;
}
