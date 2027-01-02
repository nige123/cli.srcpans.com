# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: a recipe as a folder that stands alone, and whose work it is.
use v6.d;

unit module SRCPANS::Words::EN::Kit;

my constant %SENTENCES = %(
    # ---- What is not settled
    'no-record'        => 'nothing is written down of who made this',
    'licence-unsettled' => 'its licence is not known to let it be changed and passed on',
    'owner-unsettled'  => 'who owns it is not settled. {why}',
    'makers-unsaid'    => 'it does not say what people did and what machines did',
    'not-read'         => 'nobody but its writer has read this exact code for how easy it is to follow and change',
    'not-passing'      => 'its checks do not stand now: {why}',
    'left'             => '{title} in {target} is not ready to release: {left}',
    # ---- Style
    'no-style'         => 'the {skill} skill is not on this machine, so nothing here is said to follow it',
    'style-not-read'   => 'This exact code has not been read beside the style skill, so it is not said to follow it.',
    'style-read'       => 'Read beside the skill by {by}.',
    # ---- Making one
    'not-our-code'     => '{title} in {target} is somebody’s package, or has no tested way. srcpans carries no code of its own for it to give you: srcpans show',
    'no-routine'       => 'srcpans cannot find where {routine} begins',
    'no-intent'        => 'the IZ4 of {slug} is not here as it was published',
    'written'          => '{title} is in {into}, ready to use without srcpans',
    'written-draft'    => '{title} is in {into} as a draft, and is not for release yet',
    'signed'           => '{title} is in {into}, signed',
    # ---- Checking one
    'not-a-kit'        => '{folder} has no provenance srcpans can read',
    'changed'          => 'this is not the release srcpans made: {which}. It may be good software. It is not verified.',
    'nobody-signed'    => 'its files are the ones its provenance lists, but nobody has signed for them here',
    'other-signature'  => 'the signature with it is for other files than these. It may be good software. It is not verified.',
    'not-passed'       => 'it is signed, but no signed report here says its checks passed',
    'verified'         => 'this is {name} {version} in {target}, file for file as it was signed, and its checks passed then. Other bugs are possible.',
    # ---- In the folder
    'cooked'           => 'Cooked with srcpans: {url}',
    'mark'             => 'Cooked with srcpans',
    'mark-is-yours'    => 'That line says where this came from. Keep it, move it or take it out: nothing depends on it. The authors’ notices have to stay.',
    'notice-made-from' => 'Made from {symbol} in {path}, {repository}:',
    'notice-theirs'    => 'by {authors}, under {licence}. They have not endorsed it. Their notice, in full:',
    'notice-around'    => 'The tests, the README and the packaging were written by srcpans, under Apache-2.0.',
    'readme-draft'     => '> This is a draft and not a release. Still to settle:',
    'always'           => 'Its promise:',
    'use-it'           => 'Use it',
    'expects'          => 'It takes {each}. Check what you give it: on its own it may not refuse anything else.',
    'stands-alone'     => 'It needs nothing from srcpans, no account and no network.',
    'test-it'          => 'Test it',
    'same-questions'   => 'These are the questions srcpans asked it. Keep them beside your own tests. What they do not cover:',
    'whose'            => 'Whose work it is',
    'readme-theirs'    => 'Made from [{symbol}]({url}) by {authors}, and kept under its licence, {licence}. They have not endorsed it.',
    'readme-ours'      => 'Written for srcpans, under Apache-2.0.',
    'readme-papers'    => '`NOTICE` has the credits, `LICENSES` the licences word for word, and `provenance.json` who did what, people and machines.',
    'same-copy'        => 'Is this the copy srcpans made?',
    'what-verified-means' => 'It compares every file here with the signed release, offline. Change a file and the code is still yours to use, but it is no longer that release.',
    'come-back'        => 'When to look again',
    'news'             => 'When the original changes or has a flaw: the news and any newer release are at {url}',
    'elsewhere'        => 'When you need it in {languages}: it makes the same promise there',
    'portable-tests'   => 'When you rewrite it: `t/cases.json` asks the same questions in any language',
    'promise-kept'     => 'When something else must keep the same promise: it is {promise}, in `IZ4`',
);

sub kit-in-english(--> Hash) is export { %SENTENCES }
