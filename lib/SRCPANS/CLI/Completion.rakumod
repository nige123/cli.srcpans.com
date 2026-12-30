# Copyright Nige Ltd. Author: Nigel Hamilton.
# Tab completion, written out from the list of commands.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::CLI::Commands;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::CLI::Completion;

sub completion-for(Str $shell --> Str) is export {
    given $shell {
        when 'bash' { bash() }
        when 'zsh'  { "autoload -Uz bashcompinit && bashcompinit\n" ~ bash() }
        default     { stop-with('INVALID_ARGUMENT', phrase('arguments.there-is-completion-for-bash', :$shell)) }
    }
}

sub bash(--> Str) {
    my $cases = @COMMANDS.map({ "    {.<name>}) words=\"{(|.<flags>, 'json', 'help').map('--' ~ *).join(' ')}\" ;;" }).join("\n");
    qq:to/BASH/;
    # Copyright Nige Ltd. Author: Nigel Hamilton.
    _srcpans() \{
      local words
      case "\$\{COMP_WORDS[1]\}" in
    $cases
        *) words="" ;;
      esac
      [ "\$COMP_CWORD" -eq 1 ] && words="{@COMMANDS.map(*<name>).join(' ')}"
      COMPREPLY=(\$(compgen -W "\$words" -- "\$\{COMP_WORDS[COMP_CWORD]\}"))
    \}
    complete -F _srcpans srcpans
    BASH
}
