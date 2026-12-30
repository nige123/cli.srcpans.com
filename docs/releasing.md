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
- [ ] Set the version in `META6.json`, `lib/srcpans.rakumod` and `lib/SRCPANS/CLI/Actions.rakumod`.
- [ ] Push a branch called `release-VERSION`. It builds the one-file srcpans for
      each system and proves it, and releases nothing.
- [ ] Join it to main and tag it: `git tag vVERSION && git push origin vVERSION`.
      That puts the files on GitHub, where the README's `curl` and `srcpans update` look.
- [ ] `tools/pack-release`, then the `fez upload` it names. A version on raku.land
      cannot be changed afterwards.
- [ ] Put the site up as its `docs/operating.md` says, then `srcpans refresh` from outside.
