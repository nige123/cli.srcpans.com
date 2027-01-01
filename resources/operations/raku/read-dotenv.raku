# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($given) {
    my regex space   { <[\x20 \x09]> }
    my regex name    { <[A..Z a..z _]> <[A..Z a..z 0..9 _]>* }
    my regex comment { '#' <-[\x0A]>* }
    my regex single  { "'" (<-[']>*) "'" }
    my regex double  { '"' ([ <-["\\]> || '\\' . ]*) '"' }
    my regex quoted  { <space>* [ <single> || <double> ] <space>* <comment>? }
    my regex plain   { <!before <space>* <['"]>> (<-[\x0A]>*) }
    my regex setting { [ 'export' <space>+ ]? <name> <space>* '=' [ <quoted> || <plain> ] }
    my regex line    { <space>* [ <setting> || <comment> ]? [ \x0A || $ ] }
    my %escapes = n => "\n", r => "\r", t => "\t", '"' => '"', '\\' => '\\';

    my $text = $given.subst(/ ^ \xFEFF /, '').subst(/ \x0D* "\r\n" /, "\n", :g);
    my ($at, %settings) = 0;
    while $at < $text.chars {
        my $read = $text ~~ m:pos($at)/ <line> /;
        die "INVALID_SETTINGS: line { 1 + $text.substr(0, $at).comb("\n") } cannot be read" unless $read;
        $at = $read.to;
        my $setting = $read<line><setting> or next;
        my $quoted  = $setting<quoted>;
        %settings{~$setting<name>} = do {
            if    not $quoted      { $setting<plain>[0].subst(/ <space> '#' .* /, '').subst(/ ^ <space>+ || <space>+ $ /, '', :g) }
            elsif $quoted<single>  { ~$quoted<single>[0] }
            else                   { $quoted<double>[0].subst(/ '\\' (.) /, { %escapes{~$0} // ~$/ }, :g) }
        };
    }
    %settings
}
