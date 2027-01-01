# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: what each command says it did or could not do.
# A name in braces is a slot the code fills.
use v6.d;

unit module SRCPANS::Words::EN::Actions;

my constant %SENTENCES = %(
    'nothing-tested-for-yet' =>
        'Nothing tested for “{query}” yet. These are leads',

    'a-person-says-what' =>
        'A person says what this is for: {missing}.',

    'against-takes-locked-or-reference' =>
        '--against takes locked or reference.',

    'an-address-starts-with-https' =>
        'An address starts with https://, or http://localhost for a site on this machine.',

    'coding-agents-here-already-check' =>
        'Coding agents here already check srcpans first',

    'iz4-comes-later' =>
        'Looking needs nothing more. To bring a recipe into this project you will also need iz4, from https://iz4.you: it holds what the project promises.',

    'coding-agents-here-will-now' =>
        'Coding agents here will now check srcpans first',

    'could-not-be-fetched-from' =>
        '{what} could not be fetched from {site}. {so}',

    'exported' =>
        '{name} is an ordinary Raku module in {into}',

    'is-already-there-choose' =>
        '{into} is already there. Choose a new folder.',

    'is-in-use-approved-by' =>
        '{binding} is in use, approved by {reviewer}',

    'is-not-in-use-here' =>
        '{name} is not in use here.',

    'is-not-the-code' =>
        '{file} is not the code that was approved',

    'is-ready-for-a-person' =>
        '{name} is ready for a person to judge',

    'is-ready-to-test' =>
        '{name} is ready to test; the project is as it was',

    'its-promise-has-been-reworded' =>
        'its promise has been reworded',

    'its-promise-is-gone-from' =>
        'its promise is gone from the IZ4',

    'iz4-could-not-start' =>
        'iz4 could not start the IZ4: {why}',

    'no-alerts-for-what' =>
        'No alerts for what is watched',

    'no-test-names-its-promise' =>
        'no test names its promise any more',

    'not-everything-could-be-checked' =>
        'Not everything could be checked: {name}',

    'nothing-from-srcpans' =>
        'Nothing from srcpans is in use here yet',

    'nothing-here-for-yet' =>
        'Nothing here for “{query}” yet',

    'nothing-in-use-here-needs' =>
        'Nothing in use here needs {language}',

    'of-operations-come-from-software' =>
        '{mark} of {count} operations come from software with a known flaw',

    'of-operations-have-not-been' =>
        '{mark} of {count} operations have not been checked lately',

    'of-operations-need-looking-at' =>
        '{count} of {total} operations need looking at',

    'offline-says-not-to-use' =>
        '--offline says not to use the network, and {command} needs it.',

    'only-raku-can-be-brought' =>
        'Only Raku and Python can be brought home so far: --to raku or --to python.',

    'operation-in-use-as-approved' =>
        '{count} operation{s} in use, as approved',

    'passed-every-check-it-needs' =>
        '{name} passed every check it needs',

    'so-nothing-is-known-about' =>
        'So nothing is known about what you use.',

    'still-uses-bring-it-home' =>
        '{name} still uses {title}. Bring it home first: srcpans inhouse {name} --to raku',

    'that-plan-is-for-not' =>
        'That plan is for {binding}, not {name}.',

    'the-index-is-revision' =>
        'The index is revision {revision}',

    'the-one-kept-here-still' =>
        'The one kept here still works.',

    'the-original-software-has-changed' =>
        'The original software has changed',

    'there-is-no-file' =>
        'There is no file {file}.',

    'there-is-no-pan' =>
        'There is no {value} pan. The pans are {pans}.',

    'would-be-broken' =>
        '{promise} would be broken: {name}',
);

sub actions-in-english(--> Hash) is export { %SENTENCES }
