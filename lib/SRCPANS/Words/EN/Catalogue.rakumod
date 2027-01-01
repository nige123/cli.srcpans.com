# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: recipes, their standing and the index.
# A name in braces is a slot the code fills.
use v6.d;

unit module SRCPANS::Words::EN::Catalogue;

my constant %SENTENCES = %(
    'state-discovered' =>
        'named, and no more',

    'state-specified' =>
        'described, with no package found yet',

    'state-providers-identified' =>
        'packages found',

    'state-not-assessed' =>
        'not checked',

    'state-passed' =>
        'passed',

    'state-failed' =>
        'failed',

    'state-stale' =>
        'checked too long ago, or on other code',

    'state-inconclusive' =>
        'the check did not finish',

    'state-permitted' =>
        'permissive, and recorded for each use',

    'state-permissive-as-stated' =>
        'at least one says it is permissive; not yet confirmed by a person',

    'state-unresolved' =>
        'not settled',

    'state-restricted' =>
        'none is permissive',

    'state-findings-present' =>
        'known flaws listed',

    'state-none-known' =>
        'none known',

    'state-partly-assessed' =>
        'none known for some; the rest not assessed',

    'state-draft' =>
        'a lead, not a recipe',

    'state-published' =>
        'published',

    'a-capability-is-there-twice' =>
        'The capability {slug} is in the catalogue twice',

    'its-example' =>
        'its example',

    'its-very-promise' =>
        'it keeps this very promise',

    'keeps-that-promise' =>
        '{count} here made to keep {promise}',

    'none-keeps-it' =>
        'nothing here is made to keep {promise}. Search in words to see what comes near.',

    'its-promise' =>
        'its promise',

    'its-title' =>
        'its title',

    'its-name' =>
        'its name',

    'a-package-it-can-use' =>
        'a package it can use',

    'a-search-is-at-most' =>
        'A search is at most {most} characters.',

    'checks-passed-on' =>
        '{passed} checks passed on {ran-at}',

    'has-no-iz4' =>
        '{file} has no IZ4 of its own.',

    'is-about-the-names-should' =>
        '{file} is about {named}: the names should match.',

    'is-about-the-names-should-match' =>
        '{folder} is about {slug}: the names should match.',

    'it-works-in' =>
        'it works in {language}',

    'last-checked-on' =>
        'last checked on {ran-at}',

    'names-a-provider' =>
        '{slug} names a provider, {id}, that is not here.',

    'should-make-one-promise' =>
        '{file} should make one promise.',

    'the-index-does-not-match' =>
        'The index does not match its own revision. Refresh it: srcpans refresh',

    'the-problem-it-solves' =>
        'the problem it solves',

    'the-registry-has-no-tested' =>
        'the registry has no tested implementation here',

    'there-is-no-recipe-called' =>
        'There is no recipe called {selector}. Look for one: srcpans find "what you want to do"',

    'this-srcpans-cannot-read' =>
        'This srcpans cannot read an index written as {schema}.',

    'uses-an-adapter-for-tests' =>
        '{id} uses an adapter for tests only.',

    'uses-which' =>
        '{slug} uses {ingredient}, which is not an ingredient here.',

    'what-people-call-it' =>
        'what people call it',

    'what-was-checked' =>
        'what was checked is not what is offered now',

    'your-exact-words' =>
        'your exact words',
);

sub catalogue-in-english(--> Hash) is export { %SENTENCES }
