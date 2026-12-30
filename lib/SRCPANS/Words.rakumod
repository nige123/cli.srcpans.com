# Copyright Nige Ltd. Author: Nigel Hamilton.
# The sentences srcpans is known by.  The website, the command and the docs
# all take them from here, so they are the same words everywhere.
use v6.d;

unit module SRCPANS::Words;

constant STRAPLINE      is export = 'Reuse software. Keep control.';
constant CALL-TO-ACTION is export = 'Ask your AI to check srcpans first';
constant INTRODUCTION   is export = 'Find tested recipes across languages. See what fits your project and decide what goes into your code.';
constant ACTION-HINT    is export = 'Get a prompt to paste into your coding assistant.';

constant CHECK-FIRST    is export = 'Before writing new code, check srcpans for existing recipes and ingredients that could solve the problem. Look across programming languages. Respect software licences, preserve our IZ4 promises and explain what can be reused, what needs to be written and what requires my approval. Ask before introducing new dependencies.';

#| The stacked pans in plain characters.  The website draws the same stack.
constant LOGO           is export = (
    '      _o_',
    '     [___]==',
    '  ==[_____]',
    '   [_______]==',
);

#| What srcpans is good for, in one breath.
constant IN-HOUSE       is export = 'Build quickly from other people’s repositories. Bring home the bit you need, and keep control of it.';
constant YOUR-BIT       is export = 'Use the bit that iz4 you';

#| The same instruction, about one recipe and one language.
sub check-this-first(%recipe, Str $language --> Str) is export {
    qq:to/PROMPT/.trim-trailing;
    {CHECK-FIRST}

    Start with the srcpans recipe “{%recipe<title>}” ({%recipe<slug> ~ '@' ~ %recipe<release>.split('.')[0]}) for $language:
    https://srcpans.com/recipes/{%recipe<slug>}/{$language.lc}
    If the srcpans command is installed, run: srcpans find "{%recipe<title>}" --for {$language.lc} --json
    The promise it keeps: {%recipe<promise><always>}
    PROMPT
}
