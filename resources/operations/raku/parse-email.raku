# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($message) {
    my ($head, $body) = $message.subst("\r\n", "\n", :g).split("\n\n", 2);
    my @lines   = $head.subst(/ \n $ /, '').subst(/ \n <[\x20 \x09]>+ /, ' ', :g).split("\n");
    my @headers = @lines.map({
        / ^ (<[\x21..\x39 \x3B..\x7E]>+) ':' <[\x20 \x09]>* (<-[\r]>*?) <[\x20 \x09]>* $ /
            ?? [ ~$0, ~$1 ]
            !! die 'INVALID_MESSAGE: the message does not begin with well formed headers'
    });
    %( :@headers, body => $body // '' )
}
