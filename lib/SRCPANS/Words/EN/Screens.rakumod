# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: the lines of the screens.
# A name in braces is a slot the code fills.
use v6.d;

unit module SRCPANS::Words::EN::Screens;

my constant %SENTENCES = %(
    'not-tested-yet' =>
        'not tested yet',

    'a-lead-is-a-place-to-start' =>
        'A lead is a place to start. srcpans has not run it.',

    'nobody-found-a-package-yet' =>
        'No package found yet. If you know one, tell us.',

    'a-proposal-is-a-start' =>
        'A proposal is a place to start. Nothing is published, and a person reads every one.',

    'published-checks' =>
        'published checks',

    'against' =>
        'against',

    'worked-examples' =>
        'worked examples',

    'nothing-known' =>
        'nothing known',

    'a-listed-reviewer-says-yes' =>
        'A listed reviewer says yes by signing it:',

    'agents-md-or-claude-md' =>
        'AGENTS.md or CLAUDE.md. srcpans init does that for you.',

    'and-more-with-json' =>
        '  and {more} more with --json',

    'bad-input-refused' =>
        'bad input refused',

    'every-command-takes-json-project' =>
        'Every command takes --json, --project FOLDER and --offline.',

    'every-item-in-order' =>
        'every item, in order',

    'has-a-known-flaw' =>
        'has a known flaw',

    'has-a-newer-version' =>
        'has a newer version',

    'has-somebody-cooked-this-already' =>
        'has somebody cooked this already?',

    'how-many-put-right' =>
        '; {fixes} of them put right what it gets wrong',

    'in-use-now' =>
        'in use now',

    'it-covers-the-packages-named' =>
        'It covers the packages named here, not what they bring with them.',

    'it-is-held-stays' =>
        'It is held. {in-use} stays in use.',

    'it-is-laid-out-beside' =>
        'It is laid out beside the project, not in it.',

    'made-up-input' =>
        'made-up input',

    'next-repair-it-then-prepare' =>
        'next:  repair it, then prepare and test {binding} again',

    'no-mix-yet' =>
        'no mix yet',

    'no-new-version-nobody-lists' =>
        'no new version; nobody lists its flaws',

    'none-it-only-works-out' =>
        'none: it only works out an answer',

    'not-checked-lately' =>
        'not checked lately',

    'not-watched-keep-an-eye' =>
        'not watched: keep an eye on it yourself',

    'nothing-has-changed-this-plan' =>
        'Nothing has changed. This plan is kept on this machine.',

    'nothing-in-the-project' =>
        'Nothing in the project has changed.',

    'paste-it-into-your-coding' =>
        'Paste it into your coding assistant. To make it a habit, keep it in',

    'promises-of-its-own' =>
        'said in {file}; promises of its own: {promises}',

    'srcpans-help-every-command' =>
        '{brand} srcpans help: every command',

    'the-way-back' =>
        'the way back',

    'through-another-language' =>
        'through another language',

    'try-fewer-or-plainer-words' =>
        'Try fewer or plainer words, or tell us what is missing: https://srcpans.com',

    'was-withdrawn-by-its-authors' =>
        'was withdrawn by its authors',

    'what-this-project-uses' =>
        'what this project uses, and why',

    'you-kept-hold-of-what' =>
        '{mark} You kept hold of what runs: this is exactly the change that was reviewed.',

    'your-own-code-may-share' =>
        'Your own code may share a flaw with what it replaced. Look before you decide.',

    'your-own-test' =>
        'your own test',

    'yours-in-place-of' =>
        'yours, in place of ',
);

sub screens-in-english(--> Hash) is export { %SENTENCES }
