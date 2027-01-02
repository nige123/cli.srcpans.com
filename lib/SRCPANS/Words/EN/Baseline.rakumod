# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: tests that failed before a change, and what a yes to it covers.
use v6.d;

unit module SRCPANS::Words::EN::Baseline;

my constant %SENTENCES = %(
    'passes-without' =>
        'it passes without this change, and fails with it',
    'new-failure' =>
        'it failed before, and with this change it fails in a new way: {what}',
    'is-about-it' =>
        'it fails the same way without this change, but it names {part}, so the change cannot be judged without it',
    'same-failure' =>
        'it fails the same way without this change: twice before it, and once with it',
    'not-run' =>
        'it could not be run to its end here, so nothing can be said of it',
    'sometimes' =>
        'it fails at some times and passes at others, so nothing can be said of it',
    'differs' =>
        'it does not fail the same way each time, so nobody can say it is the same failure',
    'changes-the-intent' =>
        'this change touches what iz4 protects, which a small change may not do',
    'failed-before' =>
        '{count} of {linked} linked tests fail, each the same way as without this change',
    'for-a-person' =>
        '{name} broke nothing, but {count} of this project\'s tests fail with or without it. A person must decide.',
    'scope-not-signed' =>
        'the signature does not say that some of this project\'s tests fail. Sign it as srcpans review shows, scope and all.',
    'fail-either-way' =>
        'These tests fail with this change and without it:',
    'covers' =>
        'A yes covers this change only, at {revision}. It does not say that the project works, mend those tests, or stand in for anything iz4 asks: iz4 still checks the commit.',
    'all-pass' =>
        'all {linked} linked tests pass here',
    'some-fail' =>
        '{count} of {linked} linked tests do not pass here, before anything is changed',
);

sub baseline-in-english(--> Hash) is export { %SENTENCES }
