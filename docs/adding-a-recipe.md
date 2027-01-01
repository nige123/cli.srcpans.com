<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Adding to the catalogue

srcpans keeps five things apart. A **capability** is something software needs
to do. An **ingredient** is that operation with a contract. A **provider** is
one real way to do it. A **recipe** is a useful operation made of one or more
ingredients, with cases of its own. A **mix** is the providers chosen for one
language. **Adoption** is a project's own decision, and nothing here makes it.

## A capability

Add it to its category in `catalogue/capabilities`: what it does in a
sentence, what people call it, and, when you can, what goes in, what comes out
and what must always be true. It is listed as a lead until a recipe names it.

## Software that may do it

1. Add `ARCHIVE:NAME` to its line in `catalogue/suggestions.txt`. A suggestion
   from an AI is worth the same as one from a person: a name to look up.
2. `tools/catalogue discover CAPABILITY` asks PyPI, MetaCPAN and zef's index.
   What it finds is kept on your machine. `--budget=N` limits the questions.
3. `tools/catalogue publish` writes `catalogue/leads`. Read them with
   `git diff`: is it about the right thing, and is the licence reading fair?

A stated licence is not a settled one. "BSD" alone, silence and two licences
that disagree are all unresolved, and an unresolved package cannot be adopted.

## A recipe

1. **Is it permissively licensed**, with everything it needs? If not, stop.
2. Write the cases first, in `catalogue/recipes/NAME/conformance.json`. Work
   each answer out from the rule or a published test value. Never copy it from
   a provider: two libraries can share a mistake.
3. Add the operation. A small one goes in `resources/operations/LANGUAGE/NAME`:
   a `run` in Python, Raku or JavaScript, a `sub` in Perl. It refuses by failing with a
   code first, as in `INVALID_DATE: there is no such day`. One made of others
   says so on its second line: `# uses: parse-csv`.
4. Add `catalogue/ingredients/NAME.json` and `catalogue/providers/ID.json`:
   the authors, licence, notice and dependencies of what it calls.
5. Add `recipe.json`, and an `IZ4` holding one promise.
6. Run `tools/gather-evidence`, which checks only what changed (`--all` checks
   everything), then `tools/build-index`, then `tools/run-tests`.
7. Open a pull request. A person reads the licence and the promise.

A recipe made of sound ingredients is checked as a whole. A sound CSV parser
followed by a careless number still turns 007 into 7.

## Making a Raku version of something

When another language has it and Raku does not:

1. `srcpans port NAME --from OWNER/REPO@VERSION:PATH#FUNCTION` copies only the
   functions you name, in one file. Use `#ONE,TWO` for more than one. It stops
   unless the licence at that version is, word for word, a permissive one.
2. Fill in `recipe.json`: what it must do, and at least three answers you
   worked out yourself.
3. Write `run.raku`. The author's notice is at the top and has to stay.
4. `srcpans port check NAME` tries it. A Python original is asked the same
   questions, in the sandbox, and any difference is shown. For a difference
   you chose, say why in `gaps`.
5. To share it, attach the folder to an issue. In this repo,
   `tools/take-in-port FOLDER` makes it a recipe. It fetches the original
   again first, and stops if anything about it is not as the folder says. It
   puts the Nige Ltd notice above the author's, so the port has to be ours.

It keeps the original's licence, because it was made from it. `divide-evenly`
was the first, from more-itertools.

## Taking something out

`tools/catalogue withdraw NAME --why="..."`, then `tools/build-index`. A recipe,
a provider or a package can be withdrawn. Evidence already gathered is kept.

## Another language or archive

A language needs a worker in `resources/workers`, an entry in
`SRCPANS::Provider::Worker`, and a pan in `SRCPANS::Settings`. An archive needs
a class that does `SRCPANS::Discovery::Source`. Neither changes the pipeline.
