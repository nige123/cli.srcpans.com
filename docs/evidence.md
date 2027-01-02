<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Signed evidence

srcpans can sign what it checked, and check what others signed. It is
optional. Finding, adopting and running software never needs a signature, an
account or the internet.

A signature says who made something and that it has not changed. It does not
say that the software works. That is what the checks are for, and a failure is
signed as readily as a pass.

## What you need

- [Cosign](https://docs.sigstore.dev/cosign/) v3.1.7, on the PATH or named in
  `SRCPANS_COSIGN`. Another version is not trusted until it has been tested.
- A list of who you trust, in `~/.config/srcpans/trust.json` or the file named
  in `SRCPANS_TRUST`. It may not be inside the project.
- To sign, a profile in `~/.config/srcpans/signing/NAME.json`, or the folder
  named in `SRCPANS_SIGNING`.

`srcpans trust doctor` says whether these are ready.

```json
{
  "schema": "srcpans.trust/1",
  "revision": "2027-01",
  "signers": [
    {
      "name": "build",
      "public_key": "-----BEGIN PUBLIC KEY-----\n…\n-----END PUBLIC KEY-----\n",
      "may": { "implement": ["acme.example"], "verify": ["acme.example"], "rely": ["acme.example"] }
    }
  ]
}
```

`may` gives each role the names it covers. `acme.example` covers itself and
`acme.example/anything`, and nothing else. The roles are `declare`,
`implement`, `verify`, `rely`, `release` and `catalogue`. A key that is taken back gets
`"revoked": true`, and then counts for nothing it ever signed.

```json
{ "schema": "srcpans.signing/1", "speaks_for": "acme.example", "key": "/home/me/keys/build.key", "password_file": "/home/me/keys/build.password" }
```

Both files have to be yours alone (`chmod 600`) and outside the project. They
are hidden from the project's tests while those run.

## A day with it

```sh
srcpans release make batch-orders --for raku --into ../batch-orders-raku --profile build
srcpans release verify ../batch-orders-raku
srcpans evidence make order-batches --profile build --mapping exact
srcpans evidence make order-batches --prepared --profile build
srcpans promises who-uses every-item.batch-orders.recipes.srcpans.com
srcpans deps review
srcpans evidence export --into ../pack
srcpans evidence preview ../pack
```

`--mapping` is your judgement of how your own promise compares with the
recipe’s: `exact`, `local_stronger`, `local_subset`, `partial`, `related` or
`incompatible`.
Anything but `exact` needs a reason in `--because`, which stays in your own
record. Only the first three can carry a pass.

`--prepared` signs the trial of a change that is not in use. It never touches
the evidence for what is.

Nothing is sent by these. `export` writes a folder and `preview` says what it would tell
whoever received it. Evidence about a project, and about your own code, is
marked as staying.

## A released recipe

When the recipe is code of ours, `release make` writes it as a folder that
stands on its own, runs its cases and signs the two together. The
signature covers `provenance.json`, and that has the sha256 of every file. So
`srcpans release verify FOLDER` answers for the whole folder, with no network
and no account:

| It says | When |
|---|---|
| `VERIFIED` | every file is the one that was signed, by somebody you trust |
| `KIT_CHANGED` | a file was changed, added or taken out, or `provenance.json` was rewritten to hide it |
| `EVIDENCE_MISSING` | nobody signed it |
| `EVIDENCE_UNTRUSTED` | somebody did, and you have not said you trust them |

You may change it: the licence says so. It is then yours, still made from a
srcpans recipe and no longer verified. Keep the notices, and take out
`evidence/` and `provenance.json`, which describe the other one.

A badge is a picture. What it stands for is the digest of `provenance.json`.

## How a claim stands

| Word | Meaning |
|---|---|
| checked | every check it needs passed, signed by somebody trusted to say so |
| only says so | somebody claims it and there is no report |
| failed | the newest report has a check that failed, was skipped or is missing |
| held | it cannot be used yet, and the reason is given |
| checked long ago | the newest report is older than the trust list allows |
| taken back | whoever said it withdrew it |

The newest report decides. A pass that arrives late never hides a later
failure, and one report counts once however often it arrives.

## How a signature is found

| Finding | Meaning |
|---|---|
| `valid_trusted` | genuine, and this signer may say this |
| `valid_untrusted` | genuine, and this signer may not say this here |
| `invalid` | it does not fit what it is on |
| `unavailable` | it could not be checked: no Cosign, or a key nobody here knows |
| `unsupported` | a form srcpans does not read, such as a certificate and no key |
| `absent` | nobody signed it |

## News from upstream

`srcpans upstream assess FILE` finds what came from a package, including your
own code that took its place. It changes nothing.

```json
{ "schema": "srcpans.upstream-event/1", "id": "EXAMPLE-1", "happened": "flaw", "package": "pkg:pypi/more-itertools", "versions": ["11.2.1"], "symbols": ["chunked"], "url": "https://example.test/EXAMPLE-1", "source": "read" }
```

`happened` is `flaw`, `withdrawn`, `new-version`, `source-change` or
`licence-change`. If `source` is not `read`, the news itself could not be had,
and the answer is that nothing is known.

## Who published a package

PyPI keeps a signed record for packages published from a known workflow. Say
who you expect, and where Sigstore’s list of its authorities is, in the trust
list:

```json
"publishers": { "pkg:pypi/sampleproject": { "repository": "pypa/sampleproject", "workflow": "release.yml" } },
"authorities": "/home/me/keys/trusted_root.json"
```

```sh
srcpans upstream publisher FILE --package pkg:pypi/sampleproject --record FILE.provenance.json
```

It settles one thing: that workflow uploaded these bytes. It is not about the
source in the repository, or a part taken out of the package, which needs a
claim and checks of its own. srcpans asks PyPI for the record when it fetches
a release, and reads it afterwards with no network. An old list of authorities
may not know a newer key, so renew it from time to time.

## Asking for more before adopting

`"adopt_needs": ["publisher", "evidence"]` in the trust list holds a new
adoption until the publisher is the one you named, or somebody you trust has
signed a check of that very software. A known mismatch fails. Anything that
could not be found out holds. It is looked at again when the change is
accepted. Software already in use goes on running.

## A signed index

If the trust list gives somebody the role `catalogue` for `srcpans.com`, then
`srcpans refresh` takes a new index only when they signed it, it is in date and
it is not older than the last one. Otherwise the index already here stays and
the reason is given. Searching goes on working throughout.

To go back to an older index on purpose, move `index/signed.json` out of the
folder srcpans keeps its things in, then refresh. A person signs an index with
`tools/sign-index PROFILE OUT`.

## What is in a pack

A folder in the form `iz4-exchange/1`, shared with IZ4: `manifest.json`,
`bundles/DIGEST.json` and `objects/DIGEST`. Each bundle is a Sigstore bundle
holding one in-toto Statement v1 in a DSSE envelope. Each object is named by
the SHA-256 of its bytes. srcpans measures all of it before using any.

Promises are named exactly: whose they are, the whole name, iz4’s digest of
the wording, the digest of the file, and the foundation under it.

## Sending it to your organisation’s own registry

With `SRCPANS_REGISTRY` set, as for `srcpans registry`:

```sh
srcpans evidence send ../pack                    # what would go, and where
srcpans evidence send ../pack --agree DIGEST     # send exactly that
srcpans evidence waiting                         # how each one stands
srcpans evidence stop                            # hold back what has not gone
srcpans evidence fetch PROMISE                   # bring back what it holds
```

`DIGEST` covers every statement, every record with it and the address. If any of
them changes, the yes no longer counts. A statement about a project, or about your own
code, goes without its records, which hold the lock and your reasons. Only
statements from people you trust go.

What could not be delivered waits until you run `srcpans evidence send` again.
Sending twice gets the same receipt. A receipt says it arrived. What comes back
with `fetch` is judged by your own trust list, like any other pack.

## See all of it work

`tools/evidence-demo FOLDER` plays out one promise with three projects, two
languages and a change that fails, with throwaway keys and no network. It
leaves the pack, the public keys, what srcpans makes of it in `expected.json`
and the review a person would read.

## Not there yet

- Keyless signatures, made with a certificate, are `unsupported`.
- Who published a package is only checked for PyPI, and only where it was
  published from GitHub. Every other record says it was not.
- Nothing is sent to IZ4 or to any public register. Carry the folder yourself.

## The key that signs the public index

The index at [srcpans.com](https://srcpans.com/v1/index.json) is signed by its publisher,
Nigel Hamilton, with this key, first used on 1 January 2027:

```
-----BEGIN PUBLIC KEY-----
MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEdbm/Y+zDegKlm8XDxUuMp9/3DaSD
LSjO0Vqb03gEqfVcICOTgs2Uz7tuKwnx5EC0S7L6W6u0q3E92RyYkyIt9g==
-----END PUBLIC KEY-----
```

To insist on it, add a signer to your trust list with this `public_key` and
`"may": { "catalogue": ["srcpans.com"] }`. From then on `srcpans refresh` takes a
new index only when this key signed it, it is in date, and it is not an older one
sent again. The signature says who published the index. It does not say that any
software in it works.
