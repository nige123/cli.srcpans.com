# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: planning, testing, approving and undoing a change.
# A name in braces is a slot the code fills.
use v6.d;

unit module SRCPANS::Words::EN::Change;

my constant %SENTENCES = %(
    'a-change-id-is-letters' =>
        'A change ID is letters a to f and digits, at least 8 of them.',

    'a-plan-id' =>
        'A plan ID is the 64 characters plan gave you.',

    'changed-after-the-review' =>
        '{title} changed after the review',

    'declared-when-the-candidate' =>
        'Declared when the candidate was offered; a reviewer should confirm it.',

    'acts-on-the-world' =>
        '{slug} does more than work out an answer, so it must keep one of this project\'s own promises. Name it with --promise.',

    'could-not-be-run' =>
        '{file} could not be run here, so it says nothing about this candidate. {why}',

    'fails-anyway' =>
        '{file}{more} did not pass here without this candidate either, so it cannot say whether the candidate is safe. Make it pass where there is no network and /tmp is empty.',

    'does-not-pass' =>
        '{file} does not pass with this candidate',

    'has-changed-again-since-then' =>
        '{name} has changed again since then. Roll back the latest change first.',

    'is-no-longer' =>
        '{title} is no longer in the catalogue',

    'is-no-longer-one' =>
        '{consumer} is no longer one of this project\'s promises.',

    'is-not-a-name-srcpans' =>
        '{name} is not a name srcpans can use. Try letters, digits and hyphens.',

    'is-not-in-use' =>
        '{name} is not in use here yet. Plan it first.',

    'is-not-one' =>
        '{id} is not one of this project\'s own promises.',

    'is-not-ours-to-remove' =>
        '{folder} is not ours to remove.',

    'is-still-being-explored' =>
        '{promise} is still being explored. A person agrees its words with: iz4 establish {promise}',

    'is-still-needed-by' =>
        '{language} is still needed by {users}.',

    'iz4-ran-no-test' =>
        'iz4 ran no test that names {promise}',

    'more-than-one-change-starts' =>
        'More than one change starts with {id}. Give more of it.',

    'no-tested-mix-of-works' =>
        'No tested mix of {slug} works in {target} yet.',

    'nobody-is-named-as' =>
        'Nobody is named as a reviewer yet. A person lists who may approve in {file}.',

    'nothing-has-tested-this-candidate' =>
        'Nothing has tested this candidate for {name} yet. Run: srcpans test {name}',

    'nothing-is-prepared-for-start' =>
        'Nothing is prepared for {name}. Start with: srcpans plan',

    'nothing-tests-yet-write' =>
        'Nothing tests {id} yet. Write a test that names it: iz4 test {id}',

    'see-the-project' =>
        'see the project',

    'the-adapter-changed' =>
        'the adapter changed after the review',

    'the-approval-is-for-something' =>
        'The approval is for something else.',

    'the-approval-is-not-signed' =>
        'The approval is not signed by anyone allowed to give it.',

    'the-approval-no-longer-fits' =>
        'The approval no longer fits: {why}. Test and review it again.',

    'the-candidate' =>
        'The candidate could not be laid out: {why}.',

    'the-candidate-changed' =>
        'The candidate changed after it was tested. Run: srcpans test {name}',

    'the-candidate-folder' =>
        'the candidate folder is not what was staged',

    'the-catalogue-has-no-current' =>
        'the catalogue has no current pass for {id}',

    'the-change' =>
        'The change could not be written, and {stuck} could not be put back. Restore from Git: git checkout -- {paths}',

    'the-change-could-not-be-written' =>
        'The change could not be written, so everything is as it was. Check that the project folder can be written to, then accept it again.',

    'the-earlier-is-not-kept' =>
        'The earlier {file} is not kept on this machine. Bring it back from Git.',

    'the-list-of-reviewers' =>
        'The list of reviewers is inside the project, where the change itself could edit it. Keep it outside.',

    'the-permissions-for-changed' =>
        'the permissions for {title} changed after the review',

    'the-project-as-it-is' =>
        'The project as it is',

    'the-project-changed' =>
        'the project\'s {moved} changed after the review',

    'the-project-changed-since' =>
        'The project changed since this was planned. Plan it again.',

    'the-project-own' =>
        'The project\'s own',

    'the-reviewed-change-was-altered' =>
        'the reviewed change was altered',

    'there-is-no-plan' =>
        'There is no plan {id} here. Plan again.',

    'there-is-no-reviewed-change' =>
        'There is no reviewed change {id} for this project.',

    'python-needs-a-candidate' =>
        'srcpans has no Python of its own to start from. Write it, then offer it with --candidate FILE.',

    'there-is-no-reviewed-raku' =>
        'There is no reviewed Raku way to do {recipe} yet. Offer one with --candidate FILE.',

    'this-exact-change-is-waiting' =>
        'This exact change is waiting for a person to approve it.',

    'this-plan-was-changed' =>
        'This plan was changed after it was made. Plan again.',

    'this-project-no-longer-permits' =>
        'this project no longer permits running {title}',

    'this-project-own' =>
        '{home}, this project\'s own',

    'was-new-in-that-change' =>
        '{binding} was new in that change, so there is nothing before it to go back to.',

    'no-linked-tests' =>
        'this project has no linked tests to run with it: only the recipe was checked',

    'or-the-recipes-own' =>
        'If it touches none of them, say --promise recipe: it then keeps only its own, and your tests must still pass.',

    'which-of-this-project-promises' =>
        'Which of this project\'s promises must {slug} keep? Name it with --promise.',

    'adapted-from-srcpans' =>
        'Adapted from srcpans, copyright Nige Ltd, under the Apache License 2.0: https://github.com/nige123/cli.srcpans.com',

    'written-for-this-project-nothing' =>
        'Written for this project. Nothing was copied from the package it replaces, as declared by whoever offered it.',
);

sub change-in-english(--> Hash) is export { %SENTENCES }
