# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: srcpans bringing itself up to date.
# A name in braces is a slot the code fills.
use v6.d;

unit module SRCPANS::Words::EN::Update;

my constant %SENTENCES = %(
    'updated' =>
        'srcpans is now version {latest}',

    'already-latest' =>
        'This is already the latest release, version {latest}. Nothing to do.',

    'kept' =>
        'Left as it is: the latest release, version {latest}, is no newer than this one',

    'checked' =>
        'it is the file released, by its sha256, and it runs here',

    'runs-from-source' =>
        'This srcpans was not installed as one file. Update it the way it was installed: zef upgrade srcpans, or git pull',

    'needs-curl' =>
        'curl is not on the path. Install curl, then: srcpans update',

    'cannot-write' =>
        'srcpans may not write in {folder}. Run it with the right to: sudo srcpans update',

    'no-file-for-system' =>
        'No file is released for {system}. Install it with zef: zef install srcpans',

    'cannot-reach' =>
        'The latest release could not be read at {from}. Check the network, then: srcpans update',

    'cannot-fetch' =>
        '{name} could not be fetched, so srcpans is as it was. Check the network, then: srcpans update',

    'checksum-differs' =>
        'What was fetched is not the file released: its sha256 differs. srcpans is as it was. Try again: srcpans update',

    'does-not-run' =>
        'The latest release does not run on this machine, so srcpans is as it was. Install it with zef: zef install srcpans',

    'cannot-replace' =>
        'The new file could not be put at {file}, so srcpans is as it was.',
);

sub update-in-english(--> Hash) is export { %SENTENCES }
