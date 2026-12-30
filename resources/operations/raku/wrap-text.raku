# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text, $width) {
    my @lines;
    for $text.words -> $word {
        my $fits = (@lines and @lines.tail.chars + 1 + $word.chars <= $width);
        $fits ?? (@lines.tail ~= " $word") !! @lines.push($word);
    }
    @lines;
}
