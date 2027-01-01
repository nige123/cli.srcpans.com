# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: making a Raku version of the essential part of something else.
use v6.d;

unit module SRCPANS::Words::EN::Port;

my constant %SENTENCES = %(
    'name-it-so' =>
        '--from takes the functions you need from one file: OWNER/REPO@VERSION:PATH#FUNCTION, or #ONE,TWO for more. VERSION is a tag or a commit.',
    'not-a-name' =>
        '{name} is not a name for a recipe. Use small letters and hyphens, as in chunk-evenly.',
    'no-such-version' =>
        '{repository} has nothing called {version}',
    'no-licence' =>
        '{repository} has no licence file there, so nobody has said its code may be used. Nothing was copied.',
    'not-word-for-word' =>
        '{file} in {repository} is not, word for word, a permissive licence srcpans knows. Nothing was copied. A person can read it and ask the author.',
    'file-says-otherwise' =>
        '{path} says “{terms}” of itself, and its repository says {licence}. Nothing was copied.',
    'already-in-raku' =>
        'srcpans already has {name} in Raku. Look first: srcpans show {name}',
    'started' =>
        '{folder} is ready to write in: {symbols}, {language}, {licence}',
    'not-for-a-model' =>
        'Whether an AI may read the original is yours to say: its licence does not mention it.',
    'write-it' =>
        'Say what it must do in recipe.json, with answers you worked out yourself. Then write run.raku, and keep the notice at the top of it.',
    'first-lines' =>
        "sub run() \{\n    die 'NOT_WRITTEN: write it here';\n\}",
    'not-one' =>
        '{folder} is not a port. Start one: srcpans port NAME --from SOURCE --into FOLDER',
    'still-to-say' =>
        'still to fill in: {left}',
    'original-changed' =>
        'the kept original is not the one that was fetched, so where this came from is no longer known. Start the port again.',
    'credit-is-gone' =>
        'the author’s notice must stay whole at the top of {file}. It is in LICENSE.',
    'ready' =>
        '{name} is in Raku and gives every answer you asked for',
    'not-yet' =>
        '{name} does not give every answer yet',
    'not-known' =>
        '{name} could not be checked in full',
    'cannot-ask' =>
        'the original is {language}, which srcpans cannot run to compare',
    'no-sandbox' =>
        'the original is not run without bwrap to hold it',
    'would-not-run' =>
        'the original would not run by itself: {why}',
    'the-original' =>
        'the original',
    'they-differ' =>
        'The original answers otherwise for {case}. One of the two is wrong, or you chose to differ: if so, say it in gaps.',
    'give-it' =>
        'to share it as a recipe, attach the folder to a new issue at {where}',
);

sub port-in-english(--> Hash) is export { %SENTENCES }
