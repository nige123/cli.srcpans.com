# Copyright Nige Ltd. Author: Nigel Hamilton.
# One question in, one answer out.  Only the operations named here can run.
use v5.36;
use JSON::PP;

my %operations = ('Text::CSV_XS' => \&read_csv);

my $question  = decode_json(do { local $/; <STDIN> });
my $operation = $operations{ $question->{operation} } or die "unknown operation\n";
print encode_json({ answers => [map { $operation->(@$_) } @{ $question->{many} }] });

sub read_csv ($text) {
    require Text::CSV_XS;
    my $csv = Text::CSV_XS->new({ binary => 1, strict => 0 });
    utf8::encode(my $bytes = $text);
    open my $lines, '<:encoding(UTF-8)', \$bytes or die $!;

    my @records;
    while (my $record = $csv->getline($lines)) { push @records, [map { "$_" } @$record] }
    return { result => \@records } if $csv->eof and 0 + $csv->error_diag == 2012;
    return { error => 'INVALID_CSV', message => '' . $csv->error_diag };
}
