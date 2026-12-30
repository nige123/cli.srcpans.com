<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Working on srcpans

- Read `SOURCE-MAP.md` before changing code, and change it with the code.
- `iz4 invariants` says what must stay true. The tests in `t/intent` protect it.
- Load the 321-coding-style skill for Raku, and 321-cli for anything a person
  or a program reads from the command.
- `tools/run-tests` runs everything, several files at once. `tools/prove-red`
  checks the promise tests can fail; run it when you touch one.
- After changing the catalogue or an adapter: `tools/gather-evidence`, then
  `tools/build-index`. After adding a file: `tools/refresh-meta`.
- Only permissively licensed software can be an ingredient.
- The brand is lowercase: srcpans. Its words are in `lib/SRCPANS/Words.rakumod`.
- Publishing, deploying, releasing and approving are a person's to do.
