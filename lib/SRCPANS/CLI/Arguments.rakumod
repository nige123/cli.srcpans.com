# Copyright Nige Ltd. Author: Nigel Hamilton.
# What was typed, sorted into a command, its words and its flags.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::CLI::Commands;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::CLI::Arguments;

has Str $.command;
has @.words;
has %.flags;

method read(@typed) {
    my (@words, %flags);
    my @left = @typed;
    while @left {
        my $next = @left.shift;
        if $next eq '--' { @words.append(@left); last }
        if not $next.starts-with('--') { @words.push($next); next }

        my ($name, $value) = $next.substr(2).split('=', 2);
        $value //= $name (elem) BARE-FLAGS ?? True !! value-for($name, @left);
        %flags{$name} = $value;
    }
    my $command = @words ?? @words.shift !! Str;
    my $asked   = self.new(:$command, :@words, :%flags);
    $asked!check-flags;
    $asked;
}

sub value-for(Str $name, @left --> Str) {
    return @left.shift if @left and not @left[0].starts-with('--');
    stop-with('INVALID_ARGUMENT', phrase('arguments.needs-a-value-after-it', :$name));
}

#| How this answer is wanted, worked out before anything can go wrong.
sub answer-form(@typed --> Str) is export {
    return 'json'  if '--json' (elem) @typed;
    return 'brief' if '--brief' (elem) @typed or (%*ENV<SRCPANS_BRIEF> // '') eq '1';
    'screen';
}

method !check-flags() {
    stop-with('INVALID_ARGUMENT', phrase('arguments.ask-for-json-or-brief')) if %!flags<json> and %!flags<brief>;
    my $command = $!command.defined ?? command-named($!command) !! Nil;
    my @known   = |COMMON-FLAGS, |($command ?? $command<flags>.list !! ());
    my $strange = %!flags.keys.sort.first({ $_ ne any(@known) });
    stop-with(
        'INVALID_ARGUMENT',
        phrase('arguments.no-such-flag', command => ($!command // 'srcpans'), :$strange, topic => ($!command // '')).trim,
    ) with $strange;
}

#| A word the command cannot do without.
method word(Str $what --> Str) {
    @!words[0] // stop-with('INVALID_ARGUMENT', phrase('arguments.which-one', :$what, usage => command-named($!command)<usage>));
}

method flag(Str $name) { %!flags{$name} }

method needed-flag(Str $name --> Str) {
    %!flags{$name} // stop-with('INVALID_ARGUMENT', phrase('arguments.needs-a-flag', :$!command, :$name, usage => command-named($!command)<usage>));
}
