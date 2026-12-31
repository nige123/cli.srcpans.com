# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: what a look at a project's dependencies found.
use v6.d;

unit module SRCPANS::Words::EN::Review;

my constant %SENTENCES = %(
    'advice-adopt'   => 'the language does this now',
    'advice-combine' => 'one of these may do',
    'advice-keep'    => 'keep it',
    'advice-look'    => 'is it used?',
    'advice-reuse'   => 'a tested recipe does this',
    'advice-unknown' => 'cannot tell',

    'summary' =>
        '{count} dependencies, {worth} worth a look',
    'summary-none' =>
        '{count} dependencies, and each has a reason to stay',
    'also-keep' =>
        '{count} to keep: {names}',
    'cannot-tell' =>
        'cannot tell: {what}',
    'shared' =>
        'a copy to share is in {file}: {told} named, {kept} kept back, nothing sent',

    'adopted' =>
        'this project adopted it as {name}',
    'types-only' =>
        'it is only types, for the compiler',
    'sensitive' =>
        'security, or input from strangers: a new mistake here costs more than the dependency does',
    'named-in-settings' =>
        'a script or a setting names it',
    'loaded-by-name' =>
        'no code names it, but some code works out what to load as it runs',
    'not-seen' =>
        'no code, script or setting names it. That is not proof: a plugin or another package may need it',
    'recipe-does-it' =>
        '{title}: {checks} checks passed with nothing added to the language',
    'node-does-it' =>
        'Node.js has {instead}, settled since {since}',
    'allows-older' =>
        'package.json still allows Node.js {node}',
    'toolbox' =>
        'only {count} of its parts used here: {parts}',
    'toolbox-shared' =>
        'every part of it in use is in the language now',
    'toolbox-mind' =>
        'the toolbox forgives a missing list; the language does not',
    'two-of-a-kind' =>
        '{others} is here too, and both {job}',
    'used-once' =>
        'used in one place',
    'used' =>
        'used in {places} places',
    'it-is-used' =>
        'it is used',

    'verify-not-seen' =>
        'remove it on a branch, then build, test and start the program',
    'verify-recipe' =>
        'the recipe’s own cases, then a test of what this project needs',
    'verify-built-in' =>
        'your tests, with the inputs your project really has',
    'verify-combine' =>
        'which has the fewest places to change, then your tests',

    'reading-only' =>
        'anything only seen while running: this reads files and runs nothing',
    'stopped-early' =>
        'the rest of the project: it has more files than one review reads',
    'passed-over' =>
        '{count} files too large, or not text',

    'nothing-to-read' =>
        'there is no META6.json or package.json here. Those are what it can read so far.',
    'not-json' =>
        '{name} is not JSON that can be read',
    'too-large' =>
        '{name} is too large to review',
    'only-review' =>
        'deps can review: srcpans deps review',
    'file-is-there' =>
        '{name} is there already. Give a new name.',
    'which-ending' =>
        'A copy can end in .md, .html or .json.',

    'shared-title' => 'What a look at our dependencies found',
    'not-shown'    => 'Not shown',
    'try-it'       => 'Try it on your own project',
    'left-out' =>
        '{count} other dependencies were kept back. No project, file, version or count is given. It was made by reading files, so anything only seen while running is unknown.',
);

sub review-in-english(--> Hash) is export { %SENTENCES }
