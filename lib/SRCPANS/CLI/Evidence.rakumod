# Copyright Nige Ltd. Author: Nigel Hamilton.
# The commands about signed evidence: whose word counts, what was made and
# checked, who relies on a promise, and what came from software upstream.
# Making it, reading it and showing what would leave are separate.  Sending it
# is another act again: see SRCPANS::CLI::Sending.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Kit::Folder;
use SRCPANS::Project::Intent;
use SRCPANS::Proof::Book;
use SRCPANS::Proof::Disclosure;
use SRCPANS::Proof::Maker;
use SRCPANS::Proof::Pack;
use SRCPANS::Proof::Upstream;
use SRCPANS::Signing::Cosign;
use SRCPANS::Signing::Profile;
use SRCPANS::Signing::Publisher;
use SRCPANS::Signing::Snapshot;
use SRCPANS::Signing::Trust;
use SRCPANS::Change::Workspace;
use SRCPANS::Words::Dictionary;

unit role SRCPANS::CLI::Evidence;

sub outcome(Str $code, Str $message, Bool :$ok = True, *%more --> Hash) {
    %( schema => 'srcpans.result/1', :$ok, :$code, :$message, project_changed => False, |%more );
}

method !what-to-do(Str $command, *@ways --> Str) {
    my $asked = self.asked.words[0] // @ways[0];
    return $asked if $asked eq any(@ways);
    stop-with('INVALID_ARGUMENT', phrase('proof.it-takes', :$command, ways => @ways.join(', ')));
}

method !folder-of($project?) { self.asked.flag('project') ?? self.asked.flag('project').IO !! $*CWD }

#| The pack a command reads: one it is given, or the one kept here.
method !pack(--> SRCPANS::Proof::Pack) {
    return SRCPANS::Proof::Pack.read-from(self.asked.flag('pack').IO) if self.asked.flag('pack');
    kept-pack();
}

method book(--> SRCPANS::Proof::Book) { SRCPANS::Proof::Book.new(pack => self!pack, trust => self!trust-list) }

method !trust-list() { SRCPANS::Signing::Trust.load(project => self!folder-of) }
method !profile()    { SRCPANS::Signing::Profile.named(self.asked.needed-flag('profile'), project => self!folder-of) }

# ---- Whose word counts here

method trust() {
    self!what-to-do('trust', 'doctor');
    my $cosign = SRCPANS::Signing::Cosign.found;
    my $trust  = SRCPANS::Signing::Trust.load(project => self!folder-of);
    my %facts  = cosign => ($cosign.defined ?? %( version => $cosign.version, tested => $cosign.is-tested ) !! Nil),
                 trust => %( file => ~trust-file(), revision => $trust.revision, signers => $trust.signers.map({ %( name => .<name>, may => .<may>, revoked => so .<revoked> ) }).Array );
    %facts<index> = index-standing() if $trust.expects('catalogue');
    return outcome('TOOL_UNAVAILABLE', phrase('signing.no-cosign'), :!ok, |%facts) without $cosign;
    return outcome('TOOL_UNAVAILABLE', phrase('signing.untested-cosign', version => $cosign.version, tested => 'see help trust'), :!ok, |%facts) unless $cosign.is-tested;
    return outcome('EVIDENCE_MISSING', phrase('signing.nobody-trusted', file => trust-file()), :!ok, |%facts) if $trust.is-empty;
    outcome('SHOWN', phrase('signing.ready', count => +$trust.signers), |%facts);
}

#| The signed index kept here, and whether it is still in date.
sub index-standing(--> Hash) {
    my $kept = kept-snapshot() // return %( signature => 'absent' );
    my $late = DateTime.new($kept<good_until>) < DateTime.now;
    %( |($kept<signature revision number good_until>:p), stale => $late );
}

# ---- A release

method release() {
    given self!what-to-do('release', 'make', 'write', 'verify') {
        when 'write'  { self.write-a-kit }
        when 'make'   { self!make-a-release  }
        when 'verify' { self!verify-a-pack(self.asked.words[1] // stop-with('INVALID_ARGUMENT', phrase('proof.which-pack'))) }
    }
}

method !make-a-release() {
    my $catalogue = self.catalogue;
    my %recipe    = $catalogue.wanted-recipe(self.asked.words[1] // stop-with('INVALID_ARGUMENT', phrase('proof.which-recipe')));
    my $target    = self.language(self.asked.flag('for') // 'raku');
    my %mix       = $catalogue.mix(%recipe, $target);
    stop-with('NO_TARGET_MIX', phrase('registry.not-tested-in', slug => %recipe<slug>, :$target)) unless %mix<standing> eq any(<native bridged>);
    my $into      = self.asked.needed-flag('into').IO;
    stop-with('INVALID_ARGUMENT', phrase('actions.is-already-there-choose', :$into)) if $into.e;

    my %provider = $catalogue.provider(%mix<provider>);
    my $maker    = SRCPANS::Proof::Maker.new(pack => SRCPANS::Proof::Pack.new, profile => self!profile, trust => self!trust-list, :$catalogue);
    return self.sign-a-kit($catalogue, %recipe, $target, $maker, $into) if has-own-way($catalogue, %recipe, $target);
    my %made     = $maker.implementation(%recipe, $target, %provider, %provider<rights>);
    my $release  = $maker.sign-release(%recipe, $target, $maker.release(%recipe, $target, %provider, %provider<rights>));
    $maker.pack.write-to($into);
    outcome('EVIDENCE_MADE', phrase('proof.release-made', title => %recipe<title>, :$into), recipe => %recipe<slug>, :$target, :$release, |%made, folder => ~$into);
}

#| Everything in a pack, judged by the list on this machine.  One that cannot
#| be used is said; it is never passed over.
method !verify-a-pack(Str $folder) {
    return self.verify-a-kit($folder.IO) if is-a-kit($folder.IO);
    my $book = SRCPANS::Proof::Book.new(pack => SRCPANS::Proof::Pack.read-from($folder.IO), trust => self!trust-list);
    my @all  = $book.statements.map({ %( |(.<kind name subject sha256 finding reason why signer about>:p) ) });
    my @bad  = (|@all.grep(*<finding> ne 'valid_trusted'), |$book.refused);
    my $missing = self!missing-from($book);
    my %facts = statements => @all.Array, refused => $book.refused.Array, missing => $missing.Array;
    return outcome('EVIDENCE_MISSING', phrase('proof.pack-is-empty'), :!ok, |%facts) unless @all or @bad;
    return outcome('EVIDENCE_INVALID', phrase('proof.not-genuine', count => +@bad.grep(*<finding> eq 'invalid')), :!ok, |%facts) if @bad.first(*<finding> eq 'invalid');
    return outcome('EVIDENCE_UNTRUSTED', phrase('proof.not-all-trusted', count => +@bad, all => @all + $book.refused, why => @bad[0]<why>), :!ok, |%facts) if @bad;
    return outcome('EVIDENCE_MISSING', phrase('proof.parts-missing', count => +$missing), :!ok, |%facts) if $missing;
    outcome('VERIFIED', phrase('proof.all-genuine', count => +@all), |%facts);
}

#| What the statements are about that did not come with them.
method !missing-from($book --> List) {
    $book.statements.grep({ .<kind> eq any(<implementation reliance release>) }).map(*<subject>).unique.grep({ not $book.pack.object($_).defined }).List;
}

# ---- Evidence from this project

method evidence() {
    given self!what-to-do('evidence', 'show', 'make', 'take', 'export', 'preview', 'withdraw', 'send', 'waiting', 'stop', 'fetch') {
        when 'show'     { self!show-evidence     }
        when 'make'     { self!make-evidence     }
        when 'take'     { self!take-evidence     }
        when 'export'   { self!export-evidence   }
        when 'preview'  { self!preview-evidence  }
        when 'withdraw' { self!withdraw-evidence }
        when 'send'     { self.send-evidence     }
        when 'waiting'  { self.waiting-evidence  }
        when 'stop'     { self.stop-evidence     }
        when 'fetch'    { self.fetch-evidence    }
    }
}

method !show-evidence() {
    my $kept = kept-pack-folder();
    return outcome('EVIDENCE_MISSING', phrase('proof.nothing-kept'), :!ok) unless $kept.add('manifest.json').f or self.asked.flag('pack');
    self!verify-a-pack(self.asked.flag('pack') // ~$kept);
}

#| For what is in use, or with --prepared for the change being worked on.
#| Only what is in use can be relied on, so only then is that said.
method !make-evidence() {
    my $name     = self.asked.words[1] // stop-with('INVALID_ARGUMENT', phrase('proof.which-operation'));
    my $prepared = so self.asked.flag('prepared');
    my $work     = SRCPANS::Change::Workspace.for-operation(self.project, $name);
    my $binding  = $prepared ?? ($work.kept('candidate') // {})<proposed> !! self.project.binding($name);
    stop-with('UNKNOWN_BINDING', phrase($prepared ?? 'change.nothing-is-prepared-for-start' !! 'change.is-not-in-use', :$name)) without $binding;

    my $pack   = SRCPANS::Proof::Pack.new;
    my $maker  = SRCPANS::Proof::Maker.new(:$pack, profile => self!profile, trust => self!trust-list, catalogue => self.catalogue, project => self.project);
    my $target = self.project.uses{$name}<target> // 'raku';
    $target    = $binding<provider><language> if $prepared;
    my %recipe = self.catalogue.wanted-recipe($binding<recipe>);
    my $known  = $prepared ?? Nil !! self!already-claimed($maker.release(%recipe, $target, $binding<provider>, $binding<rights>));
    my %made   = $known // $maker.implementation(%recipe, $target, $binding<provider>, $binding<rights>, tree => ($prepared ?? $work.tree !! self.project.folder));
    my $maps   = self.asked.flag('mapping');
    %made      = |%made, |$maker.reliance($name, $binding, %made<claim>, %made, mapping => $maps, because => (self.asked.flag('because') // Str), only-say => so self.asked.flag('only-say')) if $maps and not $prepared;
    keep-with($pack);
    my $went   = (|(%made<checks> // []), |(%made<use-checks> // [])).grep(*<outcome> eq 'failed').elems;
    outcome('EVIDENCE_MADE', phrase($went ?? 'proof.made-and-failed' !! 'proof.made', :$name, count => $went), binding => $name, :$prepared, |%made);
}

#| Somebody trusted here already said this very software keeps the promise.
#| One claim then serves every project that runs it.
method !already-claimed(%made) {
    my $book  = self.book;
    my $claim = $book.statements.first({
        .<kind> eq 'implementation' and .<finding> eq 'valid_trusted' and .<subject> eq %made<provider_sha256>
            and canonical(.<predicate><promise>) eq canonical(%made<promise>) and $book.implementation($_)<standing> eq 'evidenced'
    });
    $claim.defined ?? %( claim => $claim<sha256>, provider => $claim<subject>, said_by => $claim<signer> ) !! Nil;
}

sub keep-with(SRCPANS::Proof::Pack $new) {
    my $pack = kept-pack();
    $pack.add-all($new);
    $pack.write-to(kept-pack-folder());
}

#| Somebody else's pack, put with ours.  Taking it in trusts nobody new.
method !take-evidence() {
    my $folder = self.asked.words[1] // stop-with('INVALID_ARGUMENT', phrase('proof.which-pack'));
    my $pack   = SRCPANS::Proof::Pack.read-from(is-a-kit($folder.IO) ?? $folder.IO.add(EVIDENCE) !! $folder.IO);
    keep-with($pack);
    outcome('SHOWN', phrase('proof.taken-in', count => $pack.bundles.elems), bundles => $pack.bundles.elems, objects => $pack.objects.elems);
}

method !export-evidence() {
    my $into = self.asked.needed-flag('into').IO;
    stop-with('INVALID_ARGUMENT', phrase('actions.is-already-there-choose', :$into)) if $into.e;
    my $pack = self!pack;
    stop-with('EVIDENCE_MISSING', phrase('proof.nothing-kept')) unless $pack.bundles;
    $pack.write-to($into);
    outcome('EXPORTED', phrase('proof.exported', count => $pack.bundles.elems, :$into), folder => ~$into, sent => False, bundles => $pack.bundles.elems);
}

#| What each statement would tell whoever received it.  It sends nothing.
method !preview-evidence() {
    my $folder = self.asked.words[1] // stop-with('INVALID_ARGUMENT', phrase('proof.which-pack'));
    my $book   = SRCPANS::Proof::Book.new(pack => SRCPANS::Proof::Pack.read-from($folder.IO), trust => self!trust-list);
    my @each   = what-would-leave($book);
    my $kept   = @each.grep(*<stays>).elems;
    outcome('SHOWN', phrase('proof.would-leave', count => @each - $kept, :$kept), destination => (self.asked.flag('destination') // Nil), sent => False, statements => @each.Array);
}

method !withdraw-evidence() {
    my $digest = self.asked.words[1] // '';
    my $claim  = self.book.claim($digest) // stop-with('EVIDENCE_MISSING', phrase('proof.no-such-statement'));
    my $pack   = SRCPANS::Proof::Pack.new;
    my $maker  = SRCPANS::Proof::Maker.new(:$pack, profile => self!profile, trust => self!trust-list, catalogue => self.catalogue);
    my $taken  = $maker.withdraw($claim, self.asked.needed-flag('because'));
    keep-with($pack);
    outcome('EVIDENCE_MADE', phrase('proof.taken-back', name => $claim<name>), claim => $digest, withdrawal => $taken);
}

# ---- Backwards: from a promise, and from software upstream

method promises() {
    self!what-to-do('promises', 'who-uses');
    my $promise = self.asked.words[1] // stop-with('INVALID_ARGUMENT', phrase('proof.which-promise'));
    my %uses    = self.book.uses-of($promise, revision => (self.asked.flag('revision') // Str));
    my $known   = %uses<implementations> + %uses<consumers>;
    my $sure    = (|%uses<implementations>, |%uses<consumers>).grep(*<standing> eq 'evidenced').elems;
    outcome('USES_FOUND', phrase($known ?? 'proof.uses-found' !! 'proof.no-uses', :$promise, count => $known, :$sure), |%uses, scope => 'this machine');
}

method upstream() {
    return self!who-published if self!what-to-do('upstream', 'assess', 'publisher') eq 'publisher';
    my %event = read-event(self.asked.words[1] // stop-with('INVALID_ARGUMENT', phrase('proof.which-event')));
    return outcome('UNASSESSED', phrase('proof.source-not-read', package => %event<package>), :!ok, :%event) unless was-read(%event);
    my @here   = made-from(self.project, %event);
    my $ours   = ((try governing-intent(self.project.folder)) // {})<namespace> // '';
    my @others = others-made-from(self.book, %event, $ours);
    my $known  = (|@here, |@others).grep(*<relevance> eq 'known').elems;
    my $maybe  = (|@here, |@others).grep(*<relevance> eq 'possible').elems;
    my %facts  = :%event, here => @here.Array, others => @others.Array;
    return outcome('FLAW_FOUND', phrase('proof.known-affected', count => $known, :$maybe), :!ok, |%facts) if $known and %event<happened> eq any(<flaw withdrawn>);
    return outcome('UNASSESSED', phrase('proof.maybe-affected', count => $known + $maybe), :!ok, |%facts) if $known or $maybe;
    outcome('NO_ALERTS', phrase('proof.not-affected', package => %event<package>), |%facts);
}

#| Who published a file from an archive, from the record kept with it.
method !who-published() {
    my $file    = (self.asked.words[1] // stop-with('INVALID_ARGUMENT', phrase('proof.which-release'))).IO;
    my $package = self.asked.needed-flag('package');
    my $record  = self.asked.flag('record');
    stop-with('INVALID_ARGUMENT', phrase('proof.which-release')) unless $file.f and (not $record.defined or $record.IO.f);
    my %found = publisher-of($file, $package, $record.defined ?? $record.IO.slurp !! Nil, trust => self!trust-list);
    my $code  = do given %found<finding> {
        when 'valid_trusted'   { 'VERIFIED'           }
        when 'valid_untrusted' { 'EVIDENCE_UNTRUSTED' }
        when 'invalid'         { 'EVIDENCE_INVALID'   }
        default                { 'EVIDENCE_MISSING'   }
    };
    outcome($code, %found<why>, ok => $code eq 'VERIFIED', |%found, :$package, sha256 => digest-of-file($file), covers => phrase('signing.publisher-covers'));
}
