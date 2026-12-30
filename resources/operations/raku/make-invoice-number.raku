# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($last) {
    $last ~~ / (\d+) $ / or die 'NO_NUMBER: there is no number at the end';
    $last.chop($0.chars) ~ sprintf '%0*d', $0.chars, $0 + 1;
}
