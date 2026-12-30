# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) { so $text ~~ / ^ <xdigit> ** 8 ['-' <xdigit> ** 4] ** 3 '-' <xdigit> ** 12 $ / }
