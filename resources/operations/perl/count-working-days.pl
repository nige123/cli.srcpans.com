# Copyright Nige Ltd. Author: Nigel Hamilton.
use Time::Local qw(timegm_modern);

sub ($from, $to, $holidays) {
    my %away = map { days_at($_) => 1 } @$holidays;
    my @days = grep { !$away{$_} && ($_ + 3) % 7 < 5 } days_at($from) .. days_at($to) - 1;
    return scalar @days;
};

sub days_at ($date) {
    my ($year, $month, $day) = split /-/, $date;
    return timegm_modern(0, 0, 0, $day, $month - 1, $year) / 86_400;
}
