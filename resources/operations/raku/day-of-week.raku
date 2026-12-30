# Copyright Nige Ltd. Author: Nigel Hamilton.
my constant DAYS = <Monday Tuesday Wednesday Thursday Friday Saturday Sunday>;

sub run($date) { DAYS[Date.new($date).day-of-week - 1] }
