# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: running and fetching somebody else’s software.
# A name in braces is a slot the code fills.
use v6.d;

unit module SRCPANS::Words::EN::Provider;

my constant %SENTENCES = %(
    'a-release-is-fetched-over' =>
        'A release is fetched over https only.',

    'a-template-is-named-never' =>
        'A template is named, never given as a path.',

    'could-not-be-fetched-check' =>
        '{file} could not be fetched. Check the network and prepare again.',

    'did-not-unpack' =>
        '{file} did not unpack to the files that were reviewed. Nothing was kept.',

    'does-not-export' =>
        '{module} does not export {routine}.',

    'is-not-kept' =>
        '{file} is not kept on this machine. Bring it here with: srcpans prepare',

    'is-not-on-this-machine' =>
        '{file} is not on this machine, and --offline says not to fetch it.',

    'is-not-a-python-name' =>
        '{name} is not the name of a Python function',

    'is-not-the-code' =>
        '{file} is not the code that was approved. Review the change, or put the approved code back.',

    'is-outside-the-project' =>
        '{relative} is outside the project.',

    'it-did-not-say-why' =>
        'it did not say why',

    'separate-process-only' =>
        'separate process only',

    'the-kept-copy' =>
        'The kept copy of {file} is not what was published. Remove {folder} and prepare it again.',

    'the-text-is-not-well' =>
        'The text is not well-formed CSV: {why}.',

    'the-worker-answer-by-name' =>
        'The {language} worker\'s answer could not be read.',

    'the-worker-answer-by-name-too' =>
        'the {language} worker\'s answer',

    'the-worker-did-not-answer' =>
        'The {language} worker did not answer every question.',

    'the-worker-gave-back-too' =>
        'The {language} worker gave back too much.',

    'the-worker-refused' =>
        'The worker refused.',

    'the-worker-stopped' =>
        'The {language} worker stopped with an error: {why}',

    'the-worker-took-longer-than' =>
        'The {language} worker took longer than {seconds} seconds.',

    'this-operation-needs-the-raku' =>
        'This operation needs the Raku distribution {name}, which is not installed here.',

    'this-operation-needs-the-raku-distribution' =>
        'This operation needs the Raku distribution {module}, which is not installed here.',

    'this-operation-queues-work' =>
        'This operation queues work, so it must be given the queue to use.',

    'this-operation-runs-on-rakudo' =>
        'This operation runs on Rakudo, which is not installed here.',

    'this-operation-runs-on-which' =>
        'This operation runs on {language}, which is not installed here.',

    'this-srcpans-has-no-adapter' =>
        'This srcpans has no adapter called {name}. The catalogue is newer than it is: run srcpans update.',

    'what-was-fetched' =>
        'What was fetched for {file} is not the release that was reviewed. Nothing was kept.',
);

sub provider-in-english(--> Hash) is export { %SENTENCES }
