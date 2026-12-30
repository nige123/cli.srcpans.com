# Copyright Nige Ltd. Author: Nigel Hamilton.
use Encode qw(decode encode);

sub ($text) {
    return [map { my ($name, $value) = split /=/, $_, 2; [unescaped($name), unescaped($value // '')] } grep { length } split /&/, $text];
};

sub unescaped ($part) {
    my $bytes = encode('UTF-8', $part =~ tr/+/ /r);
    $bytes =~ s/%([0-9A-Fa-f]{2})/chr hex $1/ge;
    return decode('UTF-8', $bytes);
}
