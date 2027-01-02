# Copyright Nige Ltd. Author: Nigel Hamilton.
use Unicode::Normalize qw(NFD);

sub ($title) {
    # NFD splits an accented letter in two, so the accent can go and the letter stay.
    my $plain = lc(NFD($title) =~ s/\p{M}//gr);
    my @words = $plain =~ /[a-z0-9]+/g;
    return join '-', @words;
};
