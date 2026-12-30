# Copyright Nige Ltd. Author: Nigel Hamilton.
use POSIX qw(mktime strftime);

sub ($date) {
    my ($year, $month, $day) = split /-/, $date;
    return strftime('%G-W%V', 0, 0, 12, $day, $month - 1, $year - 1900);
};
