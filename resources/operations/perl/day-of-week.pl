# Copyright Nige Ltd. Author: Nigel Hamilton.
use Time::Local qw(timegm_modern);

my @days = qw(Thursday Friday Saturday Sunday Monday Tuesday Wednesday);    # day nought was a Thursday

sub ($date) { return $days[days_at($date) % 7] };

sub days_at ($date) {
    my ($year, $month, $day) = split /-/, $date;
    return timegm_modern(0, 0, 0, $day, $month - 1, $year) / 86_400;
}
