# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: what is said about what was typed.
# A name in braces is a slot the code fills.
use v6.d;

unit module SRCPANS::Words::EN::Arguments;

my constant %SENTENCES = %(
    'ask-for-json-or-brief' =>
        'Ask for --json or --brief, not both.',

    'needs-a-flag' =>
        '{command} needs --{name}. {usage}',

    'needs-a-value-after-it' =>
        '--{name} needs a value after it.',

    'no-such-flag' =>
        '{command} has no --{strange}. See: srcpans help {topic}',

    'something-went-wrong-inside-srcpans' =>
        'Something went wrong inside srcpans, and nothing was changed: {message}',

    'there-is-completion-for-bash' =>
        'There is completion for bash and zsh, not {shell}.',

    'there-is-no-command-called' =>
        'There is no command called {name}. {near}',

    'which-one' =>
        'Which {what}? {usage}',
);

sub arguments-in-english(--> Hash) is export { %SENTENCES }
