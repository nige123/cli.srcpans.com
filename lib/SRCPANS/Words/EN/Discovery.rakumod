# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: looking for software in the public archives.
use v6.d;

unit module SRCPANS::Words::EN::Discovery;

my constant %SENTENCES = %(
    'a-package-is-written' =>
        'Write a package as ARCHIVE:NAME, with one of these archives: {archives}',

    'could-not-be-read' =>
        '{source} could not be read: {why}',

    'did-not-answer-in-json' =>
        '{source} did not answer in JSON',

    'has-no-package-called' =>
        '{source} has no package called {name}',

    'it-may-do' =>
        '{package} may do {count} of the things srcpans has listed',

    'nothing-it-may-do' =>
        '{package} does not sound like anything srcpans knows of yet',

    'it-is-listed-there' =>
        'srcpans already lists it there',

    'the-budget-is-spent' =>
        'This run may ask {budget} questions and has asked them all. What it found is kept, and the next run goes on from here.',
);

sub discovery-in-english(--> Hash) is export { %SENTENCES }
