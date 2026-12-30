# Copyright Nige Ltd. Author: Nigel Hamilton.
use Time::Local qw(timegm_modern);

sub ($date, $days) { return date_at(days_at($date) + $days) };

sub days_at ($date) {
    my ($year, $month, $day) = split /-/, $date;
    return timegm_modern(0, 0, 0, $day, $month - 1, $year) / 86_400;
}

sub date_at ($days) {
    my (undef, undef, undef, $day, $month, $year) = gmtime($days * 86_400);
    return sprintf '%04d-%02d-%02d', $year + 1900, $month + 1, $day;
}
