<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Before a release

Each of these is for a person. The source is public on GitHub. No version has been
released to zef.

- [ ] Confirm the licence list in [rights.md](rights.md), Artistic above all.
- [ ] Read `NOTICE` against each project's own page.
- [ ] Decide which of the eight promises to establish.
- [ ] `tools/gather-evidence`, `tools/build-index`, `tools/run-tests`, `tools/prove-red`.
- [ ] Run them again on a machine that is not the developer's, in protected CI
      with its own reviewers list. The evidence today is from one Linux x86_64
      machine and says so.
- [ ] Try the bridges on macOS. Without `bwrap` there is no sandbox there.
- [ ] `tools/dev-install`, then the demo in a clean account.
- [ ] Set the version in `META6.json` and `lib/srcpans.rakumod`, tag, and upload with `fez`.
- [ ] Put the site up as its `docs/operating.md` says, then `srcpans refresh` from outside.
