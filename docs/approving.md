<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Who may say yes

`srcpans accept` is not an approval. It looks for one, and stops if there is
none.

A person approves by signing a Git tag that carries the whole change ID.
`srcpans review` prints the exact command. Git checks the signature against a
list of people kept **outside the project**, in `~/.config/srcpans/reviewers`
or wherever `SRCPANS_REVIEWERS` says. srcpans refuses a list inside the
project.

```
# one reviewer a line, in Git's allowed-signers form
nigel@example.com ssh-ed25519 AAAA...
```

The ID covers the proposed files, the lock, the provider and its digest, the
adapter, the permissions, the evidence, the project's IZ4, its linked tests
and the commit it was reviewed on. Change any of them and the approval no
longer fits.

## What this cannot promise

A signature shows a key was used, not who used it. Anyone who can run
commands as you, an agent included, can use a key with no passphrase or one
already unlocked. Use a key that asks for a touch. For a release, check again
in protected CI with its own list, where neither the project nor an agent can
write.
