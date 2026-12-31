# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: a copy of our own code, to give away.
use v6.d;

unit module SRCPANS::Words::EN::Contribution;

my constant %SENTENCES = %(
    'made' =>
        '{folder} holds everything that would leave, and nothing has been sent',
    'agreed' =>
        '{by} agreed that exactly this may leave. srcpans has not sent it.',
    'is-not-ours' =>
        '{name} still runs {title}. Bring it home first, and you will have something of your own to give.',
    'whose-work' =>
        'nobody has said what this code was made from, so nobody can say it may be given away. Bring it home with --from.',
    'not-a-module' =>
        '{module} is not a name for a Raku module. Try --module Orders::Batches.',
    'would-show' =>
        'nothing was written, because it would show {what}. Give the code a plain name with --module, or take that out and adopt it again.',
    'not-one' =>
        '{folder} is not a copy that srcpans contribute made',
    'changed' =>
        'that copy is not as srcpans made it. Make it again, so a person can read what would really leave.',
    'read-it' =>
        'Read every file. srcpans looked for names, secrets and places inside, and no such look finds everything.',
    'sign-it' =>
        'If it may leave, a listed reviewer says so:',
    'send-it' =>
        'a person sends it: attach the folder to a new issue at {where}',
);

sub contribution-in-english(--> Hash) is export { %SENTENCES }
