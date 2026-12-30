# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: documents, contracts, trials and permissions.
# A name in braces is a slot the code fills.
use v6.d;

unit module SRCPANS::Words::EN::Checks;

my constant %SENTENCES = %(
    'any-plain-value' =>
        'text, a number, yes or no, a list or named values',

    'a-whole-number' =>
        'a whole number',

    'yes-or-no' =>
        'yes or no',

    'a-finite-list-of-strings' =>
        'a finite list of strings',

    'a-list-of-lists' =>
        'a list of lists of strings',

    'a-list-of-non-empty' =>
        'a list of non-empty lists of strings',

    'a-whole-number-of-1' =>
        'a whole number of 1 or more',

    'cannot-be-used' =>
        '{what} cannot be used: {why}.',

    'does-not-fit-its-schema' =>
        '{what} does not fit its schema: {fault}.',

    'does-something-to-the-world' =>
        '{operation} does something to the world, so it is never tried directly. Try it with a stand-in.',

    'gave-back-something' =>
        '{operation} gave back something that is not {type}.',

    'group-has-items-not' =>
        'group {group} has {held} items, not {size}',

    'has-an-unknown-field' =>
        '{at} has an unknown field, {field}',

    'is-not-approved-here-plan' =>
        '{name} is not approved here. Plan it with: srcpans plan RECIPE --as {name}',

    'is-not-approved-here-there' =>
        '{name} is not approved here: there is no srcpans.lock in {project}.',

    'is-not-one-of' =>
        '{at} is not one of {allowed}',

    'is-not-written-as' =>
        '{at} is not written as it should be',

    'is-under-which' =>
        '{name} is under {licence}, which is not on the permissive list',

    'it-is-not-json' =>
        'it is not JSON',

    'it-is-not-utf-8' =>
        'it is not UTF-8 text',

    'it-is-too-large' =>
        'it is too large',

    'it-nests-too-deeply' =>
        'it nests too deeply',

    'it-says-the-same-key' =>
        'it says the same key twice',

    'may-not-be-used' =>
        '{title} may not be used that way: {action} needs permission, and {why}.',

    'nothing-joins-these-steps' =>
        '{id} gives {gives}, and {next} takes {takes}. Nothing joins them without changing what they mean.',

    'only-permissively-licensed-software-can' =>
        '{fault}. Only permissively licensed software can be an ingredient.',

    'row-field-became' =>
        'row {row}, field {field}: “{wanted}” became {found}',

    'takes-these-inputs' =>
        '{operation} takes {inputs}.',

    'the-adapter-for-changed-since' =>
        'The adapter for {id} changed since it was approved. Plan it again, or put the approved srcpans back.',

    'the-answer' =>
        'the answer is not the one expected',

    'the-mix-gave-a-different' =>
        'the mix gave a different number of records',

    'the-provider-stopped' =>
        'The provider stopped with an error: {message}',

    'the-recorded-permission-is' =>
        'the recorded permission is “{recorded}”',

    'there-is-an-extra-item' =>
        'there is an extra item, “{found}”',

    'there-is-no-such-file' =>
        'there is no such file',

    'there-is-nothing-to-compare' =>
        'there is nothing to compare with yet',

    'this-contract-names-no-guarantee' =>
        'this contract names no guarantee to try',

    'this-project-refuses-it' =>
        'this project refuses it',

    'this-recipe-has-no-cases' =>
        'this recipe has no cases that can be run here',

    'this-recipe-lists-no-invalid' =>
        'this recipe lists no invalid inputs',

    'this-srcpans-cannot-read' =>
        'This srcpans cannot read a lock written as {schema}.',

    'this-srcpans-does-not-know' =>
        'This srcpans does not know the type {type}.',

    'this-srcpans-does-not-know-the-guarantee' =>
        'This srcpans does not know the guarantee {name}.',

    'this-srcpans-does-not-know-the-pattern' =>
        'This srcpans does not know the pattern {pattern}.',

    'was-approved-under-not' =>
        '{name} was approved under {consumer}, not {iz4}.',

    'was-not-refused-as' =>
        '“{id}” was not refused as {error}',
);

sub checks-in-english(--> Hash) is export { %SENTENCES }
