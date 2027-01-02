# Copyright Nige Ltd. Author: Nigel Hamilton.
# Every number srcpans paces or limits itself by, and why it has that value.
use v6.d;
unit module SRCPANS::Settings;

constant MAX-DOCUMENT-BYTES  is export = 4_000_000;   # a public index is far smaller
constant MAX-NESTING         is export = 40;          # no honest document is deeper
constant MAX-ITEMS           is export = 100_000;     # one bounded call, never a stream
constant WORKER-SECONDS      is export = 20;          # a foreign call that hangs is a failure
constant MAX-WORKER-BYTES    is export = 8_000_000;   # and one that floods is too
constant MAX-WORKER-MEMORY    is export = 8 * 1024 ** 3; # address space: Rakudo reserves far more than it uses
constant GATE-SECONDS        is export = 180;         # iz4 runs the project's linked tests
constant MOST-GATE-SECONDS   is export = 7_200;       # the longest a project may ask us to wait for them
constant REASON-LINES        is export = 8;           # of a failing test, for a person to read
constant REASON-LENGTH       is export = 240;
constant IZ4-SECONDS         is export = 60;
constant EVIDENCE-DAYS       is export = 90;          # older checks need running again
constant ALERT-DAYS          is export = 3;           # after this a look upstream is too old to call clear
constant ADOPTION-DAYS       is export = 90;
constant MOST-SHOWN          is export = 6;           # findings on one screen
constant MOST-UNTESTED       is export = 5;           # capabilities shown beside the recipes found
# A look at a project's dependencies.
constant REVIEW-LARGEST-FILE is export = 1_000_000;    # bytes; code people write is smaller
constant REVIEW-LARGEST-LOCK is export = 30_000_000;
constant REVIEW-MOST-FILES   is export = 5_000;
constant REVIEW-SMALL-JOB    is export = 3;            # places to change
constant REVIEW-MEDIUM-JOB   is export = 12;
constant REVIEW-PASSES-OVER  is export = <node_modules .git .hg .svn .precomp dist build out coverage vendor local target .next .cache .venv __pycache__>;

constant COMES-WITH-A-LANGUAGE is export = <perl python rakudo node>;    # the archives that are a language itself
constant ADDS-NO-PACKAGE       is export = (|COMES-WITH-A-LANGUAGE, 'github');   # and one whose code was written again here
constant LETTERS-A-TOKEN      is export = 4;           # near enough to say about how much an agent read
constant MAX-PAGE-SIZE       is export = 50;
constant RANDOM-CASES        is export = 60;          # seeded, so a failure can be repeated
constant RANDOM-SEED         is export = 20261230;
constant MAX-QUERY-LENGTH    is export = 200;

#| The languages with a pan, in the order they hang on the rail.
constant PANS is export = <raku perl python javascript ruby>;

#| Each language's name as people write it.
constant %LANGUAGE-NAMES is export = %(
    raku       => 'Raku',
    perl       => 'Perl',
    python     => 'Python',
    javascript => 'JavaScript',
    ruby       => 'Ruby',
    rust       => 'Rust',
    go         => 'Go',
);

#| Where the latest release's files are, and which is for each system by what
#| `uname -s -m` says.  Every srcpans already installed asks for these names,
#| so they never change.
constant RELEASES-URL          is export = 'https://github.com/nige123/cli.srcpans.com/releases/latest/download';
constant %RELEASED-FILES       is export = %(
    'Linux x86_64'  => 'srcpans-linux-x86_64',
    'Darwin arm64'  => 'srcpans-macos-universal',
    'Darwin x86_64' => 'srcpans-macos-universal',
);
constant SOURCE-URL            is export = 'https://raw.githubusercontent.com/';
constant MOST-SOURCE-LINES     is export = 400;         # one function; more is a library
constant FEWEST-CASES          is export = 3;           # answers worked out by hand before a port counts as checked
constant MOST-SOURCE-FILE-BYTES is export = 5_000_000;
constant REGISTRY-SECONDS      is export = 20;          # one small question to our own registry
constant SIGNING-SECONDS       is export = 30;          # one signature, made or checked on this machine
constant SNAPSHOT-DAYS is export = 35;          # a signed index is in date this long
constant COSIGN-TESTED         is export = ('v3.1.7',);  # the versions the tests have run against
constant NEEDED-CHECKS         is export = ('conformance',);       # of an implementation; a trust list can ask for more
constant MOST-IN-A-PACK        is export = 2_000;       # files; no honest pack is near it
constant MOST-PACK-BYTES       is export = 50_000_000;
constant FETCH-CONNECT-SECONDS is export = 15;
constant FETCH-SECONDS         is export = 600;         # a slow line, and thirty megabytes

constant SITE                  is export = 'https://srcpans.com';
constant STYLE-SKILL           is export = '321-coding-style';   # the rules our code is read against
constant TRADEMARK-POLICY      is export = '0.1';                # the version of TRADEMARKS.md
constant TRADEMARK-STANDING    is export = 'draft';              # until the owner and a lawyer have read it

constant CONTRIBUTIONS-GO-TO is export = 'https://github.com/nige123/cli.srcpans.com/issues/new';

#| What each outcome code exits with.  See docs/cli.md.
constant %EXIT-FOR is export = %(
    (<FOUND PLANNED PREPARED TESTED REVIEW_READY ACCEPTED STATUS_OK INITIALISED
      ROLLBACK_READY EXPORTED REFRESHED SHOWN UPDATED RETIRABLE NO_ALERTS ALERTS_FOUND REVIEWED
      PROPOSED ALREADY_HERE SOURCE_READ POLICY_MET REPORTED CONTRIBUTION_MADE MAY_LEAVE PORT_STARTED PORT_READY
      KIT_WRITTEN EVIDENCE_MADE VERIFIED USES_FOUND BASELINE_PASSES> X=> 0).Slip,
    (<INVALID_ARGUMENT INVALID_DOCUMENT TOOL_UNAVAILABLE UNSUPPORTED_CONTRACT
      UNKNOWN_BINDING UNKNOWN_RECIPE UNKNOWN_CHANGE INTERNAL_ERROR> X=> 1).Slip,
    (<IZ4_REQUIRED PROMISE_REQUIRED TEST_REQUIRED REVIEW_REQUIRED
      PROMISE_EXPLORING CHOICE_REQUIRED PORT_UNFINISHED POLICY_REVIEW_REQUIRED
      TESTED_LIMITED REVIEW_LIMITED BASELINE_FAILS> X=> 2).Slip,
    (<IZ4_INVALID RIGHTS_UNCLEARED PROMISE_FAILED STALE_REVIEW PROMISE_MISMATCH
      PROVIDER_CHANGED LIVE_EFFECT RUNTIME_STILL_NEEDED INVALID_COMPOSITION
      AUTHORITY_INVALID FLAW_FOUND POLICY_DENIED NOT_SIGNED_IN NOT_ALLOWED
      RELEASE_REVOKED WOULD_DISCLOSE KIT_CHANGED EVIDENCE_INVALID EVIDENCE_UNTRUSTED> X=> 3).Slip,
    (<UNASSESSED SOURCE_UNAVAILABLE BUDGET_SPENT RUNTIME_MISSING NO_TARGET_MIX ARTEFACT_MISSING ADAPTER_FAILED
      EVIDENCE_MISSING>
      X=> 4).Slip,
);
