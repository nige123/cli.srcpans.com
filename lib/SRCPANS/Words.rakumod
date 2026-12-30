# Copyright Nige Ltd. Author: Nigel Hamilton.
# The sentences srcpans is known by.  The website, the command and the docs
# all take them from here, so they are the same words everywhere.
use v6.d;

unit module SRCPANS::Words;

constant STRAPLINE      is export = 'Cook software with care';
constant CALL-TO-ACTION is export = 'Ask your AI to check srcpans first';
constant INTRODUCTION   is export = 'Find tested recipes across languages. See what fits your project and decide what goes into your code.';
constant ACTION-HINT    is export = 'Get a prompt to paste into your coding assistant.';

constant CHECK-FIRST    is export = 'Before writing new code, check srcpans for existing recipes and ingredients that could solve the problem. Look across programming languages. Respect software licences, preserve our IZ4 promises and explain what can be reused, what needs to be written and what requires my approval. Ask before introducing new dependencies.';

#| Who the care is for.
constant CARE is export = (
    'Care for the people who use the software.',
    'Care for the authors whose work is reused.',
    'Care for the developers who maintain it.',
    'Care for the original human intention behind it.',
);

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
