# Copyright Nige Ltd. Author: Nigel Hamilton.
# One question in, one answer out: an operation named here, or one that
# travels with srcpans and is handed over as text.
use v5.36;
use JSON::PP;

my %operations = ('Text::CSV_XS' => \&read_csv);

my $question  = decode_json(do { local $/; <STDIN> });
my $sources   = $question->{sources};
my $operation = $sources ? answering(shipped($question->{operation})) : $operations{ $question->{operation} };
die "unknown operation\n" unless $operation;
print encode_json({ answers => [map { $operation->(@$_) } @{ $question->{many} }] });

# Each operation is a file whose first statement is the sub that does it.
# One may ask for another.
sub shipped ($name) {
    state %ready;
    state $number = 0;
    return $ready{$name} //= do {
        my $space = 'Operation' . $number++;
        no strict 'refs';
        *{"${space}::operation"} = \&shipped;
        eval "package $space; use v5.36; no warnings; $sources->{$name}" // die $@;
    };
}

sub answering ($run) {
    return sub (@inputs) {
        my $result = eval { [scalar $run->(@inputs)] };
        return { result => $result->[0] } if $result;
        return { error => $1, message => $2 } if $@ =~ /^([A-Z][A-Z0-9_]+): (.*)/s;
        return { error => 'ADAPTER_FAILED', message => "$@" };
    };
}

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
