# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($message) {
    my ($head, $body) = split /\n\n/, $message =~ s/\r\n/\n/gr, 2;
    my @lines = split /\n/, ($head // '') =~ s/\n\z//r =~ s/\n[ \t]+/ /gr, -1;
    my @headers = map { /\A([!-9;-~]+):[ \t]*([^\r]*?)[ \t]*\z/ ? [$1, $2] : die "INVALID_MESSAGE: the message does not begin with well formed headers\n" } @lines ? @lines : ('');
    return { headers => \@headers, body => $body // '' };
};
