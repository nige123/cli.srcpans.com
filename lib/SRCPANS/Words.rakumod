# Copyright Nige Ltd. Author: Nigel Hamilton.
# The sentences srcpans is known by.  The website, the command and the docs
# all take them from here, so they are the same words everywhere.
use v6.d;

unit module SRCPANS::Words;

constant STRAPLINE      is export = 'Reuse software. Keep control.';
constant CALL-TO-ACTION is export = 'Ask your AI to check srcpans first';
constant INTRODUCTION   is export = 'Find tested code across languages. Bring into your codebase just the bit you need. Decide what goes into your project and what the software is for.';
constant ACTION-HINT    is export = 'Copy a prompt for Claude Code, Codex or your favourite coding assistant.';

constant CHECK-FIRST    is export = 'Before writing new code or adding a dependency, check srcpans for an existing recipe. Show me what it does, where it comes from, what it guarantees and whether it fits this project. Ask me before adopting it.';

#| The stacked pans.  The diamond on top is IZ4's: it keeps a lid on them.
#| The website draws the same stack.
constant LOGO           is export = (
    '      _◆_',
    '     [___]==',
    '  ==[_____]',
    '   [_______]==',
);

#| What srcpans is good for, in one breath.
constant IN-HOUSE       is export = 'Build quickly from other people’s repositories. Bring the bit you need into your codebase, and keep control of it.';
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
