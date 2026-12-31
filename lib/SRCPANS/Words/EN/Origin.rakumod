# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: where a function came from, and what may be done with it.
use v6.d;

unit module SRCPANS::Words::EN::Origin;

my constant %SENTENCES = %(
    'name-it-so' =>
        '--from takes one function at one commit: OWNER/REPO@COMMIT:PATH#FUNCTION, with all 40 characters of the commit',
    'offline' =>
        '--from has to fetch the function, and --offline says not to',
    'no-such-file' =>
        '{path} could not be read at that commit',
    'not-one-function' =>
        'there are {count} functions called {symbol} there, and it has to be one',
    'too-long' =>
        '{symbol} is longer than {most} lines. Bring something smaller home.',
    'another-licence' =>
        '{repository} does not carry, at that commit, the licence srcpans recorded for {title}. Nobody has said its code may be adapted.',
    'read' =>
        '{symbol} is lines {first} to {last}, under {licence}. Nothing in the project has changed.',
    'not-for-a-model' =>
        'Its text is not shown here: nobody has recorded that this source may be sent to an AI. A person can read it in a terminal, or at its address.',
    'made-from' =>
        'Made from {symbol} in {path}:',
);

sub origin-in-english(--> Hash) is export { %SENTENCES }
