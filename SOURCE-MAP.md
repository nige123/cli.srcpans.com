<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Source map

Where to go to change a thing. Read this before you search the code.
`t/02-repo.rakutest` keeps it true: every path named here is in the repo,
and every source file in the repo is named here.

## To change...

| To change | Go to | Its tests | Changes with it |
|---|---|---|---|
| what srcpans says about itself, and the prompt for an AI | `lib/SRCPANS/Words.rakumod` | `t/30-screens.rakutest` | the website and `README.md` use the same words |
| `lib/SRCPANS/Words/EN/Update.rakumod` | In English: srcpans bringing itself up to date. |
| `lib/SRCPANS/Words/Dictionary.rakumod` | A sentence, asked for by its key. |
| `lib/SRCPANS/Words/Catalogues.rakumod` | Where each part's sentences are kept. |
| `lib/SRCPANS/Words/EN/Actions.rakumod` | In English: what each command did or could not do. |
| `lib/SRCPANS/Words/EN/Arguments.rakumod` | In English: what was typed. |
| `lib/SRCPANS/Words/EN/Catalogue.rakumod` | In English: recipes and the index. |
| `lib/SRCPANS/Words/EN/Change.rakumod` | In English: planning, testing and approving. |
| `lib/SRCPANS/Words/EN/Checks.rakumod` | In English: documents, contracts, trials and permissions. |
| `lib/SRCPANS/Words/EN/Contribution.rakumod` | In English: a copy of our own code, to give away. |
| `lib/SRCPANS/Words/EN/Project.rakumod` | In English: a project, its IZ4, agents and alerts. |
| `lib/SRCPANS/Words/EN/Provider.rakumod` | In English: running and fetching software. |
| `lib/SRCPANS/Words/EN/Screens.rakumod` | In English: the lines of the screens. |
| the opening scene, its pans, its pace and how it fills a window | `lib/SRCPANS/CLI/Welcome/Scene.rakumod` | `t/30-screens.rakutest` | |
| a command's name, help, flags or completion | `lib/SRCPANS/CLI/Commands.rakumod` | `t/30-screens.rakutest` | `docs/cli.md` |
| what a command does | `lib/SRCPANS/CLI/Actions.rakumod` | `t/20-agent-cases.rakutest` | `contracts/v1/result.schema.json` |
| how a result looks to a person | `lib/SRCPANS/CLI/Screens.rakumod` | `t/30-screens.rakutest` | |
| what is said about a dependency | `lib/SRCPANS/Review/Judge.rakumod`, `lib/SRCPANS/Review/Known.rakumod` | `t/33-dependencies.rakutest` | `docs/cli.md` |
| another kind of project to review | a module beside `lib/SRCPANS/Review/NPM.rakumod`, and `lib/SRCPANS/Review.rakumod` | `t/33-dependencies.rakutest` | |
| what a shared review may say | `lib/SRCPANS/Review/Share.rakumod` | `t/33-dependencies.rakutest` | only what is on a public list; never the reverse |
| what a coding agent is given for a problem, or is told to say | `lib/SRCPANS/Agent/Answer.rakumod`, `lib/SRCPANS/Words/EN/Agent.rakumod` | `t/32-agents.rakutest` | `docs/cli.md` |
| the tools an agent sees over MCP | `lib/SRCPANS/Agent/MCP.rakumod` | `t/32-agents.rakutest` | `docs/cli.md`; tools here only look |
| what `srcpans init` puts in a repository | `lib/SRCPANS/Project/Agents.rakumod` | `t/25-looking-after.rakutest`, `t/32-agents.rakutest` | |
| what counts as an alert for a project | `lib/SRCPANS/Project/Alerts.rakumod` | `t/26-alerts.rakutest` | `contracts/v1/alerts.schema.json`; the website makes the list |
| what is asked of, or told to, an organisation's own registry | `lib/SRCPANS/Registry.rakumod`, `lib/SRCPANS/Registry/Papers.rakumod` | `t/34-registry.rakutest` | the registry itself is a private repository, which reads these documents |
| what `--from` may fetch, and which licence it needs | `lib/SRCPANS/Change/Origin.rakumod` | `t/35-own-work.rakutest` | `docs/cli.md` |
| how a version is made of something in another language | `lib/SRCPANS/Port/Source.rakumod`, `lib/SRCPANS/Port/Draft.rakumod`, `lib/SRCPANS/Port/Check.rakumod` | `t/46-port.rakutest` | `docs/adding-a-recipe.md`, `tools/take-in-port` |
| what is in a recipe's own package, in each language | `lib/SRCPANS/Kit/Folder.rakumod`, `lib/SRCPANS/Kit/Source.rakumod`, `lib/SRCPANS/Kit/Papers.rakumod`, `lib/SRCPANS/Words/EN/Kit.rakumod` | `t/48-kits.rakutest` | `contracts/v1/provenance.schema.json`, `docs/rights.md`, `docs/evidence.md` |
| what must be settled before a recipe is given out | `lib/SRCPANS/Kit/Authorship.rakumod` | `t/48-kits.rakutest` | `docs/adding-a-recipe.md` |
| how the 321-coding-style skill is found and named | `lib/SRCPANS/Kit/Style.rakumod`, `resources/kit/idioms.md` | `t/46-port.rakutest`, `t/48-kits.rakutest` | the skill is in another repo, which is private |
| who made a recipe and who has read it | `catalogue/authorship`, `catalogue/reviews` | `t/48-kits.rakutest` | `contracts/v1/authorship.schema.json`, `contracts/v1/code-review.schema.json`; then `tools/build-index` |
| which licence texts are known word for word | `lib/SRCPANS/Port/Wording.rakumod` | `t/46-port.rakutest` | |
| how a project's own code is shared inside its organisation | `lib/SRCPANS/Registry/OwnWork.rakumod` | `t/35-own-work.rakutest` | the private registry reads and keeps the release, and tests the whole journey |
| what may leave in a copy to give away, and what is looked for in it | `lib/SRCPANS/Change/Contribution.rakumod` | `t/36-contributing.rakutest` | `docs/cli.md`. Nothing sends it, and it stays so until a person decides otherwise |
| when a build is stopped by what was approved | `lib/SRCPANS/Registry/Compliance.rakumod` | `t/34-registry.rakutest` | `docs/cli.md` |
| whose signature counts, and for what | `lib/SRCPANS/Signing/Trust.rakumod` | `t/38-evidence-that-lies.rakutest` | `docs/evidence.md` |
| what may be signed, field by field | `lib/SRCPANS/Signing/Statement.rakumod` | `t/38-evidence-that-lies.rakutest` | iz4 reads and writes the same statements: agree it there first |
| when a claim counts as checked | `lib/SRCPANS/Proof/Book.rakumod` | `t/37-evidence.rakutest`, `t/38-evidence-that-lies.rakutest` | `docs/evidence.md` |
| what the review advises about a prepared change | `lib/SRCPANS/Proof/Decision.rakumod` | `t/37-evidence.rakutest` | |
| what may leave in a pack | `lib/SRCPANS/Proof/Disclosure.rakumod` | `t/37-evidence.rakutest` | `docs/evidence.md` |
| what a plan says is covered, signed and added | `lib/SRCPANS/Proof/Outlook.rakumod` | `t/42-before-you-decide.rakutest` | |
| when an approval stops counting, and the way back | `lib/SRCPANS/Change/Authority.rakumod`, `lib/SRCPANS/Change/Accept.rakumod` | `t/43-changed-since.rakutest` | |
| which failing tests are excused because they failed before, and what a reviewer signs for then | `lib/SRCPANS/Change/Baseline.rakumod`, `lib/SRCPANS/Project/TestRun.rakumod` | `t/47-baseline.rakutest` | `docs/cli.md` |
| whether a small recipe may rest on its own promise, and how long a project's tests may take | `lib/SRCPANS/Change/Plan.rakumod`, `lib/SRCPANS/Project/Intent.rakumod` | `t/45-small-recipes.rakutest` | `docs/cli.md`, `contracts/v1/lock.schema.json` |
| what may take the place of the index kept here | `lib/SRCPANS/Signing/Snapshot.rakumod` | `t/44-refresh.rakutest`, `t/38-evidence-that-lies.rakutest` | `tools/sign-index`; the website serves the signature |
| how evidence is agreed to, sent to an organisation’s registry and stopped | `lib/SRCPANS/Proof/Outbox.rakumod`, `lib/SRCPANS/CLI/Sending.rakumod` | `t/41-sending.rakutest` | the registry’s `srcpans.evidence-offer/1`, in another repo |
| what news about a package finds | `lib/SRCPANS/Proof/Upstream.rakumod` | `t/39-upstream-news.rakutest` | `docs/evidence.md` |
| who published an upstream package | `lib/SRCPANS/Signing/Publisher.rakumod` | `t/40-publisher.rakutest` | `docs/evidence.md` |
| what a team may require before an adoption | `lib/SRCPANS/Proof/Assurance.rakumod` | `t/40-publisher.rakutest` | `docs/evidence.md` |
| when a signed index may replace the one here | `lib/SRCPANS/Signing/Snapshot.rakumod` | `t/38-evidence-that-lies.rakutest` | `tools/sign-index`; the website serves the signature |
| how srcpans updates itself | `lib/SRCPANS/Update.rakumod` | `t/31-update.rakutest` | the names in `.github/workflows/binaries.yml` |
| an outcome's exit code | `lib/SRCPANS/Settings.rakumod` | `t/20-agent-cases.rakutest`, `t/22-agent-decisions.rakutest` | `docs/cli.md` |
| which licences are allowed | `lib/SRCPANS/Rights.rakumod` | `t/intent/respect-authors.rakutest` | `docs/rights.md`; a person decides |
| what srcpans lists but nobody has checked | `catalogue/capabilities`, `catalogue/leads` | `t/15-discovery.rakutest` | `tools/catalogue`, then `tools/build-index` |
| where to look for software, and who suggested it | `catalogue/suggestions.txt`, `catalogue/references.txt` | `t/15-discovery.rakutest` | run `tools/catalogue discover` |
| an archive that is asked about software | `lib/SRCPANS/Discovery/Source.rakumod` and a class beside it | `t/15-discovery.rakutest` | `tools/catalogue`, `lib/SRCPANS/Discovery/Proposal.rakumod` |
| how gently archives are asked, and the budget | `lib/SRCPANS/Discovery/Settings.rakumod` | `t/15-discovery.rakutest` | |
| how a stated licence is read | `lib/SRCPANS/Discovery/Licence.rakumod` | `t/15-discovery.rakutest` | `docs/rights.md` |
| an operation that travels with srcpans | `resources/operations` | `t/14-operations.rakutest`, `t/47-javascript.rakutest` | its evidence must be gathered again |
| the counts srcpans quotes | `lib/SRCPANS/Catalogue/Maturity.rakumod` | `t/15-discovery.rakutest` | the website shows the same |
| a recipe, a provider or an ingredient | `catalogue/recipes`, `catalogue/providers`, `catalogue/ingredients` | `t/13-documents.rakutest` | run `tools/gather-evidence`, then `tools/build-index` |
| how a provider is joined on | `lib/SRCPANS/Provider/Adapter.rakumod` | `t/10-providers.rakutest` | its evidence must be gathered again |
| when a mix may be called working | `lib/SRCPANS/Catalogue/Standing.rakumod` | `t/intent/honest-evidence.rakutest` | |
| what counts as adoption | `lib/SRCPANS/Catalogue/Adoption.rakumod` | `t/intent/private-stays-private.rakutest` | the website's leaderboard |
| who may approve a change, and how | `lib/SRCPANS/Change/Authority.rakumod` | `t/intent/human-choice.rakutest` | `docs/approving.md`; a person decides |

## Every module

| Module | Holds |
|---|---|
| `lib/SRCPANS/CLI/Kits.rakumod` | Writing, signing and checking a recipe as a folder of its own. |
| `lib/SRCPANS/CLI/Evidence.rakumod` | The commands about signed evidence. |
| `lib/SRCPANS/CLI/Sending.rakumod` | The commands that carry signed evidence to an organisation’s registry and back. |
| `lib/SRCPANS/CLI/Screens/Evidence.rakumod` | Signed evidence as a person reads it. |
| `lib/SRCPANS/Proof/Assurance.rakumod` | What a team may ask for before new software is adopted. |
| `lib/SRCPANS/Signing/Publisher.rakumod` | Who published an upstream package, from the archive’s signed record. |
| `lib/SRCPANS/Proof/Book.rakumod` | What signed statements add up to: who keeps a promise, and who relies on it. |
| `lib/SRCPANS/Proof/Decision.rakumod` | Keep, compare or investigate a prepared change, and why. |
| `lib/SRCPANS/Proof/Disclosure.rakumod` | What a pack would tell somebody. |
| `lib/SRCPANS/Proof/Maker.rakumod` | Runs the checks, and has the result signed. |
| `lib/SRCPANS/Proof/Outbox.rakumod` | Signed statements on their way to the organisation’s own registry. |
| `lib/SRCPANS/Proof/Outlook.rakumod` | What a person would want to know before a plan is carried out. |
| `lib/SRCPANS/Proof/Pack.rakumod` | Signed statements and what they are about, as a folder. |
| `lib/SRCPANS/Proof/Release.rakumod` | Exactly what was made, and from what, written down to be signed. |
| `lib/SRCPANS/Proof/Upstream.rakumod` | What of ours came from a package there is news about. |
| `lib/SRCPANS/Signing/Base64.rakumod` | Bytes as text and back, strictly. |
| `lib/SRCPANS/Signing/Cosign.rakumod` | Sigstore’s own tool, run with no network. |
| `lib/SRCPANS/Signing/Judge.rakumod` | What one signed bundle is worth here. |
| `lib/SRCPANS/Signing/Profile.rakumod` | A key to sign with, and whose word it is. |
| `lib/SRCPANS/Signing/PromiseRef.rakumod` | One promise, named exactly. |
| `lib/SRCPANS/Signing/Published.rakumod` | The exact promise of each published recipe. |
| `lib/SRCPANS/Signing/Snapshot.rakumod` | The offline index, signed, and never put back by mistake. |
| `lib/SRCPANS/Signing/Statement.rakumod` | What can be signed, and the strict form of it. |
| `lib/SRCPANS/Signing/Trust.rakumod` | Who is trusted here, for what. |
| `lib/SRCPANS/Words/EN/Sending.rakumod` | In English: evidence on its way to a registry. |
| `lib/SRCPANS/Words/EN/Proof.rakumod` | In English: what was made and checked, and what to do. |
| `lib/SRCPANS/Words/EN/Signing.rakumod` | In English: signatures, keys and whose word counts. |
| `tools/evidence-demo` | Leaves the evidence of the three-project story in a folder, for another tool to check. |
| `tools/sign-index` | Signs the public index. A person runs it. |
| `bin/srcpans` | The srcpans command: reuse software, keep control. |
| `rakupp/Digest/SHA256/Native.rakumod` | SHA-256 under Raku++, from the compiler. |
| `lib/SRCPANS/Binding.rakumod` | From a local name to the approved provider, using only what is on this machine: the lock, the project's files and the kept upstream releases. |
| `lib/SRCPANS/CLI.rakumod` | From what was typed to one answer and one exit code. |
| `lib/SRCPANS/CLI/Actions.rakumod` | What each command does. |
| `lib/SRCPANS/CLI/Arguments.rakumod` | What was typed, sorted into a command, its words and its flags. |
| `lib/SRCPANS/CLI/Commands.rakumod` | The one list of commands. |
| `lib/SRCPANS/CLI/Completion.rakumod` | Tab completion, written out from the list of commands. |
| `lib/SRCPANS/CLI/Dress.rakumod` | How words are dressed for a person: colour, marks and a row of air on a terminal; the words alone anywhere else. |
| `lib/SRCPANS/CLI/Screens.rakumod` | Each result as a person reads it: the title, where things stand, and the one thing to do next. |
| `lib/SRCPANS/CLI/Welcome.rakumod` | What a person meets when they type srcpans and nothing else. |
| `lib/SRCPANS/CLI/Welcome/Scene.rakumod` | The opening scene: dots fall like a curtain into the language pans, the pans share what they made, and their lids go on. Rust and Go join when the window has room. |
| `lib/SRCPANS/Catalogue.rakumod` | The public catalogue as one index: what recipes there are, who provides them for each language, and what has been checked. |
| `lib/SRCPANS/Catalogue/Adoption.rakumod` | Which recipes independent public projects really use. |
| `lib/SRCPANS/Catalogue/Builder.rakumod` | Builds the one public index from the reviewed files in catalogue/. |
| `lib/SRCPANS/Catalogue/Promise.rakumod` | A recipe's own promise, read from its IZ4 by the official tool. |
| `lib/SRCPANS/Catalogue/Records.rakumod` | A recipe as data, the same for the command, the JSON API and Agent view. |
| `lib/SRCPANS/Catalogue/Search.rakumod` | Finding a recipe from ordinary words, and saying why each one was found. |
| `lib/SRCPANS/Catalogue/Standing.rakumod` | INVARIANT honest-evidence.srcpans.com lives here in code: what may be said about a mix, given what was checked, on what, and when. |
| `lib/SRCPANS/Catalogue/Capabilities.rakumod` | What software needs to do, whether or not anyone has checked a way to do it: the capabilities, the packages that may solve each, and what has been withdrawn. |
| `lib/SRCPANS/Catalogue/Maturity.rakumod` | INVARIANT honest-evidence.srcpans.com: how far a capability has got, as separate answers to separate questions. |
| `lib/SRCPANS/Discovery/Fetch.rakumod` | Asks the public archives, gently. |
| `lib/SRCPANS/Discovery/Licence.rakumod` | INVARIANT respect-authors.srcpans.com lives here in code: what an archive says about a licence, read without guessing. |
| `lib/SRCPANS/Discovery/Likeness.rakumod` | How like a capability a package sounds, judged on its own words, with the reasons. |
| `lib/SRCPANS/Discovery/Pipeline.rakumod` | Takes a capability from a name to software somebody could check, a stage at a time. |
| `lib/SRCPANS/Discovery/Priority.rakumod` | What to work on next, as a sum anyone can check. |
| `lib/SRCPANS/Discovery/Proposal.rakumod` | From a package to what it might be good for: what its author could offer as ingredients. |
| `lib/SRCPANS/Discovery/Settings.rakumod` | How gently the public archives are asked, and how much of anything one run may spend. |
| `lib/SRCPANS/Discovery/Source.rakumod` | What every source of software can be asked. |
| `lib/SRCPANS/Discovery/Source/MetaCPAN.rakumod` | Perl distributions, from MetaCPAN's public API. |
| `lib/SRCPANS/Discovery/Source/PyPI.rakumod` | Python packages, from PyPI's JSON API. |
| `lib/SRCPANS/Discovery/Source/RosettaCode.rakumod` | Programming tasks, from the public list on Rosetta Code. |
| `lib/SRCPANS/Discovery/Source/Zef.rakumod` | Raku distributions, from zef's own index. |
| `lib/SRCPANS/Discovery/Trail.rakumod` | What happened to each capability on its way into the catalogue: one line an event, in order, never rewritten. |
| `lib/SRCPANS/Provider/Shipped.rakumod` | Small operations that travel with srcpans, one file each, in the language they are written in: resources/operations/LANGUAGE/NAME. |
| `lib/SRCPANS/Words/EN/Discovery.rakumod` | In English: looking for software in the public archives. |
| `tools/catalogue` | The maintainer's workbench: discover, status, queue, show, publish, withdraw. |
| `lib/SRCPANS/Change/Accept.rakumod` | Puts an approved change into use, whole, and only while everything it was reviewed against is still so. |
| `lib/SRCPANS/Change/Authority.rakumod` | Who may say yes. |
| `lib/SRCPANS/Change/Baseline.rakumod` | Which failing tests are the candidate's doing, and what an approval beside known failures covers. |
| `lib/SRCPANS/Change/Examine.rakumod` | Tests a candidate: the recipe's cases, the contract's guarantees, what is in use today, and the project's own linked tests with the candidate in. |
| `lib/SRCPANS/Change/Inhouse.rakumod` | Bringing one operation home: readable Raku in the project's own repository, in place of a package. |
| `lib/SRCPANS/Change/Contribution.rakumod` | INVARIANT private-stays-private.srcpans.com lives here in code: a copy of our own code to give away, and who agreed that it may leave. |
| `lib/SRCPANS/Change/Origin.rakumod` | One function in a public repository at one commit: where it is, its bytes, and whether its licence is the one recorded. |
| `lib/SRCPANS/Kit/Authorship.rakumod` | Whose work a recipe's code is, who has read it, and what is not settled yet. |
| `lib/SRCPANS/Kit/Folder.rakumod` | A recipe as a folder that needs nothing else, and whether a folder is still that one. |
| `lib/SRCPANS/Kit/Papers.rakumod` | The papers that go with the code: licences, notice, README, tests and package file. |
| `lib/SRCPANS/Kit/Source.rakumod` | A recipe's code as an ordinary module in its own language. |
| `lib/SRCPANS/Kit/Style.rakumod` | Which revision of our coding style is here, and whether code may say it follows it. |
| `lib/SRCPANS/Port/Check.rakumod` | Whether a port is finished: its words, its credit, its answers, and the original asked the same. |
| `lib/SRCPANS/Port/Draft.rakumod` | The folder a port is written in, with the author's notice already there. |
| `lib/SRCPANS/Port/Source.rakumod` | The essential part of public software at one commit, and the licence it is under there. |
| `lib/SRCPANS/Port/Wording.rakumod` | Which licence a file is, read word for word. |
| `lib/SRCPANS/Change/Plan.rakumod` | Works out what adopting a recipe would mean here, and changes nothing. |
| `lib/SRCPANS/Change/Prepare.rakumod` | Turns a decision to try something into a candidate: the exact files that would change, laid out where they can be tested. |
| `lib/SRCPANS/Change/Retire.rakumod` | Can this project do without a language?  Only when nothing in use needs it. |
| `lib/SRCPANS/Change/Review.rakumod` | The exact change a person is asked to accept, with an ID that means it and nothing else. |
| `lib/SRCPANS/Change/Workspace.rakumod` | The place a candidate is tried: a copy of the project, outside it, with the proposed lock staged on top. |
| `lib/SRCPANS/Contract.rakumod` | What one operation takes, gives back and guarantees, whoever provides it. |
| `lib/SRCPANS/Document.rakumod` | Reading and writing documents nobody can quietly bend: strict JSON, one canonical spelling, a digest of it, and writes that happen whole or not at all. |
| `lib/SRCPANS/Evidence/Cases.rakumod` | The inputs a provider is tried on: the recipe's own cases, and valid inputs made from a seed so that any failure can be made again. |
| `lib/SRCPANS/Evidence/Trial.rakumod` | Tries a provider and says exactly what was found. |
| `lib/SRCPANS/Failure.rakumod` | One kind of failure, with a stable code a program can act on. |
| `lib/SRCPANS/Home.rakumod` | Where srcpans keeps what belongs to this machine and never to a project or the public: plans, trials, changes and upstream releases. |
| `lib/SRCPANS/Mix.rakumod` | Two ingredients in one pan. |
| `lib/SRCPANS/Project.rakumod` | The project that is adopting something: its manifest, its lock, its linked tests, and an exact picture of all of them to compare against later. |
| `lib/SRCPANS/Agent/Answer.rakumod` | From a person's problem to code in their language, in one small answer. |
| `lib/SRCPANS/Agent/MCP.rakumod` | srcpans for an agent that speaks MCP: two tools, and they only look. |
| `lib/SRCPANS/Words/EN/Agent.rakumod` | What srcpans says to a coding agent, and has it tell a person. |
| `lib/SRCPANS/Review.rakumod` | A look at what a project depends on, from reading it alone. |
| `lib/SRCPANS/Review/Files.rakumod` | The files of a project, read and never run, up to a limit. |
| `lib/SRCPANS/Review/Reading.rakumod` | A project's own manifest or lock. |
| `lib/SRCPANS/Review/Raku.rakumod` | What a Raku project depends on, and where it is used. |
| `lib/SRCPANS/Review/NPM.rakumod` | What a JavaScript or TypeScript project depends on, brings and uses. |
| `lib/SRCPANS/Review/Known.rakumod` | What a language now does by itself, what does the same job, and what to leave alone. |
| `lib/SRCPANS/Review/Judge.rakumod` | What to do about one dependency, and why. |
| `lib/SRCPANS/Review/Share.rakumod` | A copy of a review with nothing private in it. |
| `lib/SRCPANS/Words/EN/Review.rakumod` | In English: what a look at dependencies found. |
| `lib/SRCPANS/Project/Agents.rakumod` | Tells the coding agents that work in a repository to check srcpans first. |
| `lib/SRCPANS/Project/Alerts.rakumod` | What has happened to the original software since this project took it in, worked out on this machine. |
| `lib/SRCPANS/Project/TestRun.rakumod` | One linked test, run once on its own and shut in, with everything it said kept. |
| `lib/SRCPANS/Project/Intent.rakumod` | What the project says it is for, asked of the official iz4 tool. |
| `lib/SRCPANS/Provider/Adapter.rakumod` | The fixed list of adapters. |
| `lib/SRCPANS/Provider/Artefact.rakumod` | Brings an upstream release onto this machine once, checks it is the one that was reviewed, and keeps it. |
| `lib/SRCPANS/Provider/Local.rakumod` | A provider the team owns: readable Raku in the project's own repository. |
| `lib/SRCPANS/Provider/Native.rakumod` | The operations Raku itself, or a Raku distribution, already does well. |
| `lib/SRCPANS/Provider/Worker.rakumod` | Runs one call of another language's code in a process of its own. |
| `lib/SRCPANS/Provider/Runtime.rakumod` | Which Raku this is, and which one a trial runs in. |
| `lib/SRCPANS/Rights.rakumod` | Respect for the people whose work is reused. |
| `lib/SRCPANS/Schema.rakumod` | Checks a document against its schema in contracts/v1. |
| `lib/SRCPANS/Settings.rakumod` | Every number srcpans paces or limits itself by, and why it has that value. |
| `lib/SRCPANS/Words.rakumod` | The sentences srcpans is known by. |
| `lib/srcpans.rakumod` | srcpans: use a good operation from any language under a name of your own, and keep hold of what runs and why. |
| `lib/SRCPANS/Registry.rakumod` | A line to the organisation's own private registry, when it has one. |
| `lib/SRCPANS/Registry/Papers.rakumod` | A release to approve and what a lock uses, written for a registry. |
| `lib/SRCPANS/Registry/OwnWork.rakumod` | Code one project brought home, as a release to approve, and laid out in the next project from one. |
| `lib/SRCPANS/Registry/Compliance.rakumod` | Whether what a project uses is what its organisation approved. |
| `lib/SRCPANS/Words/EN/Registry.rakumod` | In English: an organisation's own private registry. |
| `lib/SRCPANS/Words/EN/Origin.rakumod` | In English: where a function came from, and what may be done with it. |
| `lib/SRCPANS/Words/EN/Baseline.rakumod` | In English: tests that failed before a change, and what a yes to it covers. |
| `lib/SRCPANS/Words/EN/Kit.rakumod` | In English: a recipe as a folder of its own. |
| `lib/SRCPANS/Words/EN/Port.rakumod` | In English: making a version of the essential part of something else. |
| `lib/SRCPANS/Update.rakumod` | srcpans replaces its own file with the latest release's, once that is proven. |
| `lib/SRCPANS/Update/Release.rakumod` | The latest release: its file for this system, its sha256 and the fetching. |
| `resources/workers/javascript-worker.mjs` | One question in, one answer out, in Node.js. |
| `resources/workers/perl-worker.pl` | One question in, one answer out. |
| `resources/workers/python-worker.py` | One question in, one answer out.  Only the operations named here can run. |
| `resources/workers/raku-worker.raku` | Tries one local Raku routine that nobody has approved yet, in the sandbox. |
| `tools/build-index` | Builds the public index from catalogue/ and puts it in resources/, where a release carries it for use without the internet. |
| `tools/build-binary` | Compiles srcpans with Raku++ into one fast file. |
| `tools/dev-srcpans` | Runs srcpans from this checkout with the development libraries, from any folder. |
| `tools/demo` | The whole story in about half a minute, in a throwaway project. |
| `tools/dev-install` | Packs this checkout as it would be released and installs that package for development. |
| `tools/gather-evidence` | Runs each recipe's own cases against each of its providers, here and now, and writes down what happened. |
| `tools/take-in-port` | Turns a finished port into a recipe of its own, once the original is fetched again and is the same. |
| `tools/prove-red` | A test that cannot fail proves nothing. |
| `tools/pack-release` | Gets the package for raku.land ready and installs it as a stranger would; sends it nowhere. |
| `tools/refresh-meta` | Lists every module and resource in META6.json, so none is left out of a release. |
| `tools/run-tests` | Runs every test, several at once. |

## Seams and traps

- The released files are called `srcpans-linux-x86_64` and `srcpans-macos-universal`, each with a `.sha256`. Every srcpans already installed asks for those names: never rename them.
- Where the development setup is missing, only `t/01-installs.rakutest` runs. zef runs it on every machine srcpans is installed on, so it may need nothing but Raku.
- `use srcpans` and `mixin` are what other people's code calls: `lib/srcpans.rakumod`.
- `srcpans.lock` in a project is read at run time by every version after the one that wrote it: `contracts/v1/lock.schema.json`.
- The website is Perl. It carries a copy of `resources/index.json`, and works out for itself what `lib/SRCPANS/Catalogue/Search.rakumod`, the standing of a mix and the records say here. Its own test, 22-same-as-the-command, compares the two, so change both together.
- In that index, `adapters` has the exact identity of each adapter. A reader that cannot run this code compares it with the one in a check result: when they differ, the result is about something else.
- `--brief` field order is the contract in `docs/cli.md`: add at the end, never reorder.
- The tests in `t/intent` protect promises by name. A change to what they assert is the owner's decision.
- Changing a worker in `resources/workers` changes its adapter's identity, so evidence and approvals for it lapse.
