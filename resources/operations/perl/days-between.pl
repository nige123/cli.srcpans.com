# Copyright Nige Ltd. Author: Nigel Hamilton.
use Time::Local qw(timegm_modern);

sub ($from, $to) { return int(days_at($to) - days_at($from)) };

sub days_at ($date) {
    my ($year, $month, $day) = split /-/, $date;
    return timegm_modern(0, 0, 0, $day, $month - 1, $year) / 86_400;
}
