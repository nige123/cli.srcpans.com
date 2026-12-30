<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Adding a recipe, a provider or a language

1. **Is it permissively licensed**, with everything it needs? If not, stop.
2. Add `catalogue/ingredients/NAME.json` if the operation is new: what goes in,
   what comes out, what it guarantees, and what it does to the world.
3. Add `catalogue/providers/NAME.json`: the exact release and digest, authors,
   licence, notice and dependencies. It names an adapter from
   `lib/SRCPANS/Provider/Adapter.rakumod`; it cannot bring one.
4. Add `catalogue/recipes/NAME/`: `recipe.json`, `conformance.json` with answers
   worked out independently, and an `IZ4` made with `iz4 init` in a folder of
   its own, holding one promise.
5. Run `tools/gather-evidence`, then `tools/build-index`, then `tools/run-tests`.
6. Open a pull request. A person reviews the licence reading and the promise.

A new language needs a worker in `resources/workers`, an entry in
`SRCPANS::Provider::Worker`, and a pan in `SRCPANS::Settings`.
