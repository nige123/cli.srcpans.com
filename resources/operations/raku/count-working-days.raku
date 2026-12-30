# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($from, $to, @holidays) {
    my @days = Date.new($from) ..^ Date.new($to);
    +@days.grep({ .day-of-week < 6 and .Str ne any(@holidays) });
}
