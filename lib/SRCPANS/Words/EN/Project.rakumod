# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: a project, its IZ4, its agents and its alerts.
# A name in braces is a slot the code fills.
use v6.d;

unit module SRCPANS::Words::EN::Project;

my constant %SENTENCES = %(
    'mcp-is-not-json' =>
        '.mcp.json is not something srcpans can add to safely. Put this in it: "srcpans": { "command": "srcpans", "args": ["mcp"] }',

    'cannot-be-read' =>
        '{file} cannot be read: {why}',

    'is-a-link' =>
        '{name} is a link to a file outside this project.',

    'is-not-a-git-repository' =>
        '{folder} is not a Git repository. Start one with: git init',

    'iz4-answer-and-its-exit' =>
        'iz4\'s answer and its exit code disagree',

    'iz4-could-not-read' =>
        'iz4 could not read this project\'s IZ4: {message}.',

    'iz4-gave-no-answer' =>
        'iz4 gave no answer that could be read',

    'iz4-gave-no-answer-that-could-be-read' =>
        'iz4 {command} gave no answer that could be read.',

    'iz4-speaks-another-form' =>
        'This srcpans reads {schema}; this iz4 speaks {theirs}.',

    'iz4-took-too-long' =>
        'iz4 {command} took too long to answer.',

    'the-iz4-tool' =>
        'The iz4 tool is not installed here. Get it from https://iz4.you and try again.',

    'the-linked-tests-took-longer' =>
        'the linked tests took longer than {seconds} seconds. To allow half an hour: git config srcpans.testSeconds 1800',

    'test-seconds' =>
        'srcpans.testSeconds is {own}. It must be a whole number of seconds, from 1 to {most}.',

    'the-srcpans-marks' =>
        'The srcpans marks in {name} are not one whole pair. Remove what is left of them and run srcpans init again.',

    'there-is-no-folder-at' =>
        'There is no folder at {folder}.',

    'this-project-has-not-said' =>
        'This project has not said what it is for. Start its IZ4 before it adopts anything.',

    'what-the-site-sent' =>
        'What the site sent is not a list of alerts, so nothing is known about what you use.',

    'your-own-code' =>
        'your own code',
);

sub project-in-english(--> Hash) is export { %SENTENCES }
