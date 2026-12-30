# Copyright Nige Ltd. Author: Nigel Hamilton.
# How gently the public archives are asked, and how much of anything one run
# may spend.  Each limit can be lowered for a run; see tools/catalogue.
use v6.d;
unit module SRCPANS::Discovery::Settings;

constant ASKS-AS            is export = 'srcpans-discovery/1 (+https://srcpans.com)';
constant MOST-REQUESTS      is export = 900;         # in one run, over every source
constant SECONDS-BETWEEN    is export = 0.4;         # two questions to the same source
constant SECONDS-TO-ANSWER  is export = 60;
constant MOST-TRIES         is export = 2;
constant MOST-SOURCE-BYTES  is export = 40_000_000;  # zef's whole index is 12 MB
constant FRESH-DAYS         is export = 7;           # after this a kept answer is asked about again
constant MOST-LEADS         is export = 3;           # from a search, for one capability and source
constant ENOUGH-LIKENESS    is export = 6;           # below this a package is not worth a person's time

#| What may be spent on AI in a run.  Nothing in the pipeline calls one yet.
constant AI-BUDGET-PENCE    is export = 0;
