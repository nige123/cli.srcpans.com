# Copyright Nige Ltd. Author: Nigel Hamilton.
# What each command does.  Each gives back one result, the same for every
# reader; nothing here prints.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Words;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Agent::Answer;
use SRCPANS::Catalogue;
use SRCPANS::CLI::Evidence;
use SRCPANS::Proof::Outlook;
use SRCPANS::Signing::Published;
use SRCPANS::CLI::Kits;
use SRCPANS::CLI::Sending;
use SRCPANS::Catalogue::Records;
use SRCPANS::Project;
use SRCPANS::Proof::Decision;
use SRCPANS::Signing::Snapshot;
use SRCPANS::Signing::Trust;
use SRCPANS::Project::Agents;
use SRCPANS::Project::Alerts;
use SRCPANS::Project::Intent;
use SRCPANS::Provider::Local;
use SRCPANS::Provider::Worker;
use SRCPANS::Change::Baseline;
use SRCPANS::Change::Accept;
use SRCPANS::Change::Authority;
use SRCPANS::Change::Examine;
use SRCPANS::Change::Inhouse;
use SRCPANS::Change::Contribution;
use SRCPANS::Change::Origin;
use SRCPANS::Change::Plan;
use SRCPANS::Change::Prepare;
use SRCPANS::Change::Retire;
use SRCPANS::Change::Review;
use SRCPANS::Discovery::Fetch;
use SRCPANS::Discovery::Proposal;
use SRCPANS::Evidence::Trial;
use SRCPANS::Port::Check;
use SRCPANS::Port::Draft;
use SRCPANS::Kit::Source;
use SRCPANS::Kit::Style;
use SRCPANS::Port::Source;
use SRCPANS::Registry;
use SRCPANS::Registry::Compliance;
use SRCPANS::Registry::Papers;
use SRCPANS::Registry::OwnWork;
use SRCPANS::Review;
use SRCPANS::Review::Share;
use SRCPANS::Rights;
use SRCPANS::Update;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::CLI::Actions does SRCPANS::CLI::Evidence does SRCPANS::CLI::Sending does SRCPANS::CLI::Kits;

has $.asked is required;
has $!catalogue;
has $!project;

constant VERSION is export = '0.6.0';

method catalogue() { $!catalogue //= SRCPANS::Catalogue.load(|(from => $_ with $!asked.flag('catalogue') // %*ENV<SRCPANS_CATALOGUE>)) }
method project()   { $!project //= SRCPANS::Project.at($!asked.flag('project') // $*CWD) }

sub result(Str $code, Str $message, Bool :$project_changed = False, *%more --> Hash) {
    %( schema => 'srcpans.result/1', ok => True, :$code, :$message, :$project_changed, |%more );
}

method language($value --> Str) {
    my $language = $value.lc;
    return $language if $language eq any(PANS);
    stop-with('INVALID_ARGUMENT', phrase('actions.there-is-no-pan', :$value, pans => PANS.join(', ')));
}

# ---- Look

method find() {
    return self!find-by-promise($!asked.flag('promise')) if $!asked.flag('promise');
    my $query    = $!asked.words.join(' ') || $!asked.word('question');
    my $all      = so $!asked.flag('all');
    my $language = $!asked.flag('for') ?? self.language($!asked.flag('for')) !! Str;
    my @found    = $.catalogue.find($query, target => $language, from => $!asked.flag('from') // Str, :$all);
    my %approved = self!approved-here($language);
    my @recipes  = @found.map({ %( |found-record($.catalogue, $_, |(language => $_ with $language)), |(approved => $_ with %approved<releases>{.<recipe><slug>}) ) }).sort({ not .<approved>:exists });
    my @untested = $query ?? $.catalogue.find-untested($query).head(MOST-UNTESTED).map({ capability-record($.catalogue, .<capability>) }) !! ();
    result('FOUND', found-in-words($query, +@recipes, +@untested),
        :$query, matched => 'words', target => $language, recipes => @recipes.Array, untested => @untested.Array, revision => $.catalogue.revision, |(registry => $_ with %approved<said>));
}

#| The very promise, by its whole name and, if it was given, its digest.
#| Nothing that only sounds like it is offered.
method !find-by-promise(Str $asked --> Hash) {
    my $revision = $!asked.flag('revision');
    my $language = $!asked.flag('for') ?? self.language($!asked.flag('for')) !! Str;
    my @exact    = $.catalogue.recipes.grep({ .<promise><id> eq $asked and (not $revision or published-promise($_)<revision> eq $revision) });
    my @recipes  = @exact.map({ found-record($.catalogue, %( recipe => $_, why => [phrase('catalogue.its-very-promise')] ), |(:$language with $language)) });
    result('FOUND', phrase(@recipes ?? 'catalogue.keeps-that-promise' !! 'catalogue.none-keeps-it', promise => $asked, count => +@recipes),
        query => $asked, matched => 'exact_promise', target => $language, recipes => @recipes.Array, untested => [], revision => $.catalogue.revision);
}

sub found-in-words(Str $query, Int $recipes, Int $untested --> Str) {
    return "$recipes recipe{'s' if $recipes != 1} for “$query”" if $recipes;
    phrase($untested ?? 'actions.nothing-tested-for-yet' !! 'actions.nothing-here-for-yet', :$query);
}

#| One step from a problem to code: find and show together, and no more than
#| an agent needs.  Any language may be asked for; what it lacks is said.
method solve() {
    my $problem  = $!asked.words.join(' ') || $!asked.word('problem');
    my $language = ($!asked.flag('for') // 'raku').lc;
    my %answer   = answer-to($problem, $.catalogue, :$language);
    my %approved = self!approved-here($language);
    %answer<approved> = $_ with %approved<releases>{(%answer<recipe> // '').split('@')[0]};
    %answer<registry> = $_ with %approved<said>;
    my $message  = %answer<recipe>
        ?? phrase('agent.answered-recipe', title => %answer<title>, language => %LANGUAGE-NAMES{%answer<language>})
        !! phrase(%answer<found> eq 'leads' ?? 'agent.answered-leads' !! 'agent.answered-nothing', :$problem);
    result('FOUND', $message, |%answer);
}

method show() {
    my $untested = self!untested-capability($!asked.word('recipe'));
    return result('SHOWN', $untested<title>, |capability-record($.catalogue, $untested)) if $untested;
    my %recipe = $.catalogue.wanted-recipe($!asked.word('recipe'));
    result(
        'SHOWN',
        %recipe<title>,
        |recipe-record($.catalogue, %recipe, |($!asked.flag('for') ?? (language => self.language($!asked.flag('for'))) !! ())),
    );
}

#| A capability with no recipe yet, or nothing.
method !untested-capability(Str $slug) {
    return Nil if $.catalogue.recipe($slug);
    my $capability = $.catalogue.capability($slug) // return Nil;
    $capability<recipe>.defined ?? Nil !! $capability;
}

#| What the project depends on, and whether each still earns its place.
method deps() {
    stop-with('INVALID_ARGUMENT', phrase('review.only-review')) unless ($!asked.words[0] // 'review') eq 'review';
    my @changes = $.project.lock<bindings> ?? decisions-for($.project, self.book) !! ();
    my %review  = review-of($.project.folder, $.catalogue, $.project.lock, may-be-none => so @changes);
    my %shared  = shareable(%review, $.catalogue);
    my $file    = $!asked.flag('export') ?? $!asked.flag('export').IO !! Nil;
    write-copy(%shared, $file) if $file;
    my $worth   = worth-a-look(%review<findings>).elems;
    my $message = phrase($worth ?? 'review.summary' !! 'review.summary-none', count => %review<findings>.elems, :$worth);
    result('REVIEWED', $message, |%review, |(decisions => @changes.Array if @changes), |(shared => %( file => ~$file, told => %shared<findings>.elems, kept => %shared<kept-back> ) if $file));
}

#| For somebody who wrote a package: what it could offer here.  Only the
#| package's own name is sent, and only to the archive it is in.
method propose() {
    stop-with('INVALID_ARGUMENT', phrase('actions.offline-says-not-to-use', command => 'propose')) if $!asked.flag('offline');
    my $fetch = SRCPANS::Discovery::Fetch.new(folder => private-folder('sources'));
    my %found = proposal-for($!asked.word('package'), $.catalogue.capabilities, $fetch);
    my $count = +%found<capabilities>;
    result('SHOWN', phrase($count ?? 'discovery.it-may-do' !! 'discovery.nothing-it-may-do', package => %found<package><id>, :$count), |%found);
}

method prompt() {
    my $slug     = $!asked.words[0];
    my $language = self.language($!asked.flag('for') // 'raku');
    my $text     = $slug.defined ?? check-this-first($.catalogue.wanted-recipe($slug), %LANGUAGE-NAMES{$language}) !! CHECK-FIRST;
    result('SHOWN', CALL-TO-ACTION, prompt => $text, keep_in => <CLAUDE.md AGENTS.md>.Array);
}

# ---- An organisation's own registry

#| What our own registry has approved, by recipe.  It is asked for its list
#| and never told the question; when it does not answer, that is said.
method !approved-here($language --> Hash) {
    return %() if $!asked.flag('offline');
    my $registry = SRCPANS::Registry.configured // return %();
    my $releases = try $registry.releases;
    return %( said => phrase('registry.not-asked') ) without $releases;
    my @ready = $releases.grep({ .<adoptable> and (not $language or .<target> eq $language) });
    %( releases => %( @ready.map({ .<recipe> => %( release => .<digest>, provider => .<provider><id>, target => .<target> ) }) ) );
}

method registry() {
    stop-with('INVALID_ARGUMENT', phrase('registry.offline')) if $!asked.flag('offline');
    given $!asked.words[0] // 'status' {
        when 'status'  { self!registry-status  }
        when 'propose' { self!registry-propose }
        when 'take'    { self!registry-take    }
        when 'check'   { self!registry-check   }
        when 'news'    { self!registry-news    }
        when 'usage'   { self!registry-usage   }
        default        { stop-with('INVALID_ARGUMENT', phrase('registry.what-it-takes')) }
    }
}

method !registry-status() {
    my %said = SRCPANS::Registry.wanted.ask('/v1/status');
    result('STATUS_OK', phrase('registry.connected', organisation => (%said<organisation> // phrase('registry.no-policy')), name => %said<you><name>),
        organisation => %said<organisation>, policy => %said<policy>, you => %said<you>);
}

method !registry-propose() {
    my $what     = $!asked.words[1] // stop-with('INVALID_ARGUMENT', phrase('registry.what-it-takes'));
    my $registry = SRCPANS::Registry.wanted;
    my %paper    = self!release-to-propose($what);
    my %said     = $registry.ask('/v1/releases', %paper);
    result(%said<code>, phrase(%said<code> eq 'PROPOSED' ?? 'registry.proposed' !! 'registry.already-here', title => %paper<title>),
        release => %said<digest>, page => "{$registry.address}/releases/%said<digest>");
}

#| An operation whose code is the project's own, or a recipe as listed.
method !release-to-propose(Str $what --> Hash) {
    my $binding = $!asked.flag('for') ?? Nil !! $.project.binding($what);
    return own-release-paper($.project, $.catalogue, $what, $binding) if $binding.defined and $binding<provider><kind> eq 'local';
    release-paper($.catalogue, $.catalogue.wanted-recipe($what), self.language($!asked.flag('for') // 'raku'));
}

method !registry-take() {
    my $digest = $!asked.words[1] // '';
    stop-with('INVALID_ARGUMENT', phrase('registry.which-release')) unless $digest ~~ / ^ <[0..9 a..f]> ** 64 $ /;
    my %release   = SRCPANS::Registry.wanted.ask("/v1/releases/$digest")<release>;
    my %candidate = take-release($.project, $.catalogue, %release, $digest, as => ($!asked.flag('as') // Str), promise => ($!asked.flag('promise') // Str));
    prepared(%candidate<binding>, %candidate);
}

#| For a build to stop on.
method !registry-check() {
    my @releases = SRCPANS::Registry.wanted.releases;
    my %intent   = ask-iz4-kindly($.project.folder);
    my @judged   = compliance($.project.uses, @releases, -> $name, %binding { self!standing-of-binding($name, %binding, %intent)<drift>.List });
    my $code     = worst-of(@judged);
    my @wrong    = @judged.grep(*<outcome> ne 'MET');
    my $which    = @wrong.map({ "{.<name>} ({.<why>})" }).join(', ');
    stop-with($code, phrase('registry.not-met', count => +@wrong, all => +@judged, :$which), uses => @judged.Array) if @wrong;
    result($code, @judged ?? phrase('registry.met', count => +@judged) !! phrase('registry.nothing-in-use'), uses => @judged.Array);
}

#| News about what this project uses, as our own registry sees it.  A build
#| can stop on it: known to affect it is 3, and not known is never all clear.
method !registry-news() {
    my $registry = SRCPANS::Registry.wanted;
    my %said     = $registry.ask('/v1/upstream');
    my @releases = $registry.releases;
    my @touched  = news-of($.project.uses, %said<news>.List, @releases);
    my $ours     = names-by-release($.project.uses, @releases).keys.Set;
    my @blind    = %said<coverage>.grep({ .<watched> ne 'fresh' and .<releases> ∩ $ours }).map(*<origin>);
    my $which    = @touched.map({ "{.<names>.join(' and ')} ({.<event>}: {.<why>})" }).join(', ');
    my %all      = news => @touched.Array, unwatched => @blind.Array;
    stop-with('FLAW_FOUND', phrase('registry.news-affects', count => +@touched.grep(*<assessment> eq 'AFFECTED'), :$which), |%all) if @touched.first(*<assessment> eq 'AFFECTED');
    stop-with('UNASSESSED', phrase('registry.news-to-weigh', count => +@touched, :$which), |%all) if @touched;
    stop-with('UNASSESSED', phrase('registry.not-watched', count => +@blind, which => @blind.join(', ')), |%all) if @blind;
    result('NO_ALERTS', phrase('registry.no-news'), |%all);
}

#| Shown first, and sent only when that is asked for in so many words.
method !registry-usage() {
    my %passed   = promises-that-hold($.project.folder);
    my %paper    = usage-paper($.project.lock, $.project.uses, -> $promise { %passed{$promise} }, comparisons($!asked.flag('compared') // ''));
    return result('SHOWN', phrase('registry.would-send'), report => %paper, sent => False) unless $!asked.flag('send');
    my %said = SRCPANS::Registry.wanted.ask('/v1/usage', %paper);
    result('REPORTED', phrase('registry.sent', counts_as => %said<counts_as>), report => %paper, sent => True, counts_as => %said<counts_as>);
}

my constant COMPARED = <exact stronger subset unconfirmed incompatible>;

#| How each of the project's promises compares, from "exact" or "NAME=exact,…".
sub comparisons(Str $said --> Callable) {
    my %for = $said.split(',', :skip-empty).map({ .contains('=') ?? (.split('=', 2)[0].trim => .split('=', 2)[1].trim) !! ('*' => .trim) });
    stop-with('INVALID_ARGUMENT', phrase('registry.a-comparison-is')) unless all(%for.values.map({ $_ eq any(COMPARED) }));
    -> $name { %for{$name} // %for<*> // 'unconfirmed' };
}

# ---- Adopt

method status() {
    my $project  = $.project;
    my %intent   = ask-iz4-kindly($project.folder);
    my %lock     = $project.lock;
    my @bindings = %lock<bindings>.sort(*.key).map({ self!standing-of-binding(.key, .value, %intent) });
    my @drifted  = @bindings.grep(*<drift>);
    result('STATUS_OK', how-things-stand(+@drifted, +@bindings),
        intent => %intent, bindings => @bindings.Array, runtimes => runtimes-in-use(%lock), next => next-for(%intent, @bindings));
}

sub ask-iz4-kindly(IO::Path $folder --> Hash) {
    my %found = governing-intent($folder);
    return %(
        present  => True,
        valid    => True,
        |(%found<file namespace sha256>:p),
        promises => own-promises(%found).map({ %( id => .<id>, digest => .<digest> ) }).Array,
    );
    CATCH { when X::SRCPANS { return %( present => .code ne 'IZ4_REQUIRED', valid => False, code => .code, message => .message ) } }
}

sub next-for(%intent, @bindings) {
    return { action => 'init', human_input => ['purpose', 'people'] } unless %intent<present>;
    return { action => 'plan', binding => @bindings.first(*<drift>)<name> } if @bindings.first(*<drift>);
    { action => 'find' };
}

#| One operation in use, and anything that has moved since it was approved.
method !standing-of-binding(Str $name, %binding, %intent --> Hash) {
    my %provider = %binding<provider>;
    my @drift = gather {
        .take for |self!promise-drift(%binding<promise>, %intent);
        take $_ with self!provider-drift(%provider);
    };
    my $home = %provider<kind> ne 'local' && 'raku' ne %provider<language> && self!has-native-way(%binding<recipe>);
    %( :$name, recipe => "%binding<recipe>\@%binding<release>", provider => %provider<id>, title => %provider<title>, version => %provider<version>,
       kind => %provider<kind>, language => %provider<language>, promise => %binding<promise><consumer>, drift => @drift.Array,
       |(opportunity => 'inhouse' if $home) );
}

method !promise-drift(%approved, %intent --> List) {
    return () if rests-on-recipe(%approved);            # nothing of this project's to move
    my $promise = (%intent<promises> // []).first(*<id> eq %approved<consumer>);
    gather {
        take phrase('actions.its-promise-is-gone-from')      if %intent<valid> and not $promise;
        take phrase('actions.its-promise-has-been-reworded') if $promise and $promise<digest> ne %approved<consumer_digest>;
        take phrase('actions.no-test-names-its-promise')     unless $.project.tests-naming(%approved<consumer>);
    }.List;
}

method !provider-drift(%provider) {
    if %provider<kind> eq 'local' {
        my $file = file-in-project($.project.folder, %provider<file>);
        return $file.f && digest-of-file($file) eq %provider<digest> ?? Nil !! phrase('actions.is-not-the-code', file => %provider<file>);
    }
    return Nil without %provider<artefact>;
    kept-artefact(%provider<artefact>);
    CATCH { when X::SRCPANS { return .message } }
    Nil;
}

method !has-native-way(Str $slug --> Bool) {
    my $recipe = $.catalogue.recipe($slug);
    $recipe.defined and $.catalogue.mix($recipe, 'raku')<standing> eq 'native';
}

method plan() {
    my %plan = plan-adoption($.project, $.catalogue, recipe => $!asked.word('recipe'), target => self.language($!asked.flag('for') // 'raku'),
        as => $!asked.flag('as') // Str, promise => $!asked.flag('promise') // Str, from => $!asked.flag('from') // Str);
    %( |%plan, message => "%plan<recipe> for %plan<target>, as %plan<binding>", outlook => outlook-for($.project, $.catalogue, self.book, %plan) );
}

method prepare() {
    my $name = $!asked.word('operation');
    my $said = $!asked.needed-flag('plan');
    my %plan = $said.IO.f ?? checked-plan(read-json-file($said)) !! kept-plan($said);
    stop-with('INVALID_ARGUMENT', phrase('actions.that-plan-is-for-not', binding => %plan<binding>, :$name)) if %plan<binding> ne $name;
    prepared($name, prepare-plan($.project, %plan, offline => so $!asked.flag('offline')));
}

sub prepared(Str $name, %candidate, Str :$code = 'PREPARED' --> Hash) {
    result($code, phrase('actions.is-ready-to-test', :$name), binding => $name, provider => %candidate<proposed><provider>, files => %candidate<files>.keys.sort.Array,
        candidate => digest-of(%candidate), next => { action => 'test', binding => $name });
}

method test() {
    my $name    = $!asked.word('operation');
    my $against = $!asked.flag('against') // 'locked';
    stop-with('INVALID_ARGUMENT', phrase('actions.against-takes-locked-or-reference')) if $against ne 'locked' | 'reference';
    my %trial = examine($.project, $.catalogue, $name, :$against);
    judged(%trial, 'TESTED', phrase('actions.passed-every-check-it-needs', :$name), next => { action => 'review', binding => $name });
}

#| Its own checks passed and some of the project's tests fail as they did
#| before it.  That is for a person to weigh, so it is never told as done.
sub limited(%trial, Str $good, %facts --> Hash) {
    my %scope = %trial<checks>.first(*<scope>)<scope>;
    %( |result($good eq 'TESTED' ?? 'TESTED_LIMITED' !! 'REVIEW_LIMITED', phrase('baseline.for-a-person', name => %facts<binding>, count => +%scope<known_failures>), |%facts, :%scope), ok => False );
}

method baseline() {
    my %found = baseline-of($.project);
    my $count = +%found<failures> + %found<not_run>;
    return %( |result('UNASSESSED', %found<reason> // phrase('change.no-linked-tests'), |%found, schema => 'srcpans.result/1'), ok => False ) unless %found<linked>;
    return result('BASELINE_PASSES', phrase('baseline.all-pass', linked => %found<linked>), |%found, schema => 'srcpans.result/1') unless $count;
    %( |result('BASELINE_FAILS', phrase('baseline.some-fail', :$count, linked => %found<linked>), |%found, schema => 'srcpans.result/1'), ok => False );
}

#| The same facts whatever the verdict; the verdict decides the code.
sub judged(%trial, Str $good, Str $words, *%more --> Hash) {
    my %facts = binding => %trial<binding>, promise => %trial<promise><consumer> // %trial<proposed><promise><consumer>, checks => %trial<checks>, |%more;
    given %trial<outcome> {
        when 'pass'    { return result($good, $words, |%facts) }
        when 'limited' { return limited(%trial, $good, %facts) }
        when 'fail' {
            my %bad = %trial<checks>.first({ .<required> and .<outcome> eq 'fail' });
            return %(
                |result(
                    'PROMISE_FAILED',
                    phrase('actions.would-be-broken', promise => %facts<promise>, name => (%bad<discrepancy><words> // %bad<name>)),
                    |%facts,
                ),
                ok   => False,
                next => { action => 'repair' },
            );
        }
    }
    my %gap = %trial<checks>.first({ .<required> and .<outcome> ne 'pass' }) // {};
    %(
        |result(
            'UNASSESSED',
            phrase('actions.not-everything-could-be-checked', name => (%gap<why> // %gap<discrepancy><words> // %gap<name> // 'nothing ran')),
            |%facts,
        ),
        ok   => False,
        next => { action => 'test' },
    );
}

method review() {
    my $name   = $!asked.word('operation');
    my %change = review-candidate($.project, $name);
    my %lock   = $.project.lock;
    my %after  = |%lock, bindings => %( |%lock<bindings>, $name => %change<proposed> );
    judged(%change, 'REVIEW_READY', phrase('actions.is-ready-for-a-person', :$name),
        change => may-be-decided(%change<outcome>) ?? %change<id> !! Nil, previous => %change<previous>, proposed => %change<proposed>, patch => %change<patch_text>,
        in_use => %change<previous> ?? %change<previous><provider><title> !! Nil, runtimes_after => runtimes-in-use(%after), rights => %change<proposed><rights>,
        |(next => %( action => 'approve', human_input => ['signature'], tag => tag-for(%change<id>), change => %change<id>, |(scope => scope-line($_) with %change<scope>) ) if may-be-decided(%change<outcome>)));
}

# ---- Decide

method accept() {
    my %decision = accept-change($.project, $.catalogue, $!asked.word('change'));
    result(
        'ACCEPTED',
        phrase('actions.is-in-use-approved-by', binding => %decision<binding>, reviewer => %decision<reviewer>),
        :project_changed,
        |%decision,
        schema => 'srcpans.result/1',
        next   => { action => 'commit', files => %decision<files> },
    );
}

method rollback() {
    my %candidate = prepare-rollback($.project, $!asked.word('change'));
    prepared(%candidate<binding>, %candidate, code => 'ROLLBACK_READY');
}

method inhouse() {
    my $name = $!asked.word('operation');
    stop-with('INVALID_ARGUMENT', phrase('actions.only-raku-can-be-brought')) unless can-come-home(my $language = self.language($!asked.flag('to') // 'raku'));
    my $file = $!asked.flag('candidate');
    stop-with('INVALID_ARGUMENT', phrase('actions.there-is-no-file', :$file)) if $file.defined and not $file.IO.f;
    my $origin = self!origin-for($name, $_) with $!asked.flag('from');
    return function-read($name, $origin) if $origin.defined and not $file.defined;
    prepared(
        $name,
        bring-home(
            $.project,
            $.catalogue,
            $name,
            :$language,
            module => $!asked.flag('module') // Str,
            source => ($file.defined ?? $file.IO.slurp !! Str),
            :$origin,
        ),
    );
}

method !origin-for(Str $name, Str $said --> Hash) {
    my $binding = $.project.binding($name) // stop-with('UNKNOWN_BINDING', phrase('change.is-not-in-use', :$name));
    read-origin($said, $binding, $.project.policy, offline => so $!asked.flag('offline'));
}

#| What a person sees of a function before writing their own.  Something that
#| reads this for a model gets where it is, and the text only when it may.
sub function-read(Str $name, %origin --> Hash) {
    my $may-show = %origin<may_go_to_a_model> || $*OUT.t;
    result('SOURCE_READ', phrase('origin.read', symbol => %origin<symbol>, first => %origin<lines>[0], last => %origin<lines>[1], licence => %origin<licence>),
        binding => $name, origin => where-from(%origin), licence => %origin<licence>, |(text => %origin<text> if $may-show), |(withheld => phrase('origin.not-for-a-model') unless $may-show));
}

method retire() {
    my $language = self.language($!asked.word('language'));
    check-can-retire($.project.lock, $language);
    result('RETIRABLE', phrase('actions.nothing-in-use-here-needs', language => %LANGUAGE-NAMES{$language}), runtime => $language);
}

# ---- Set up

#| Set a repository up: its agents check srcpans first, and a person says
#| what the project is for.  Nobody's words are made up for them.
method init() {
    my %intent = ask-iz4-kindly($.project.folder);
    my $has-iz4 = (%intent<code> // '') ne 'TOOL_UNAVAILABLE';          # agents can look without it
    stop-with('IZ4_INVALID', %intent<message>) if $has-iz4 and %intent<present> and not %intent<valid>;

    my @said    = %intent<valid> ?? () !! self!say-what-it-is-for();
    my @files   = install-for-agents($.project.folder);
    my $message = @files ?? phrase('actions.coding-agents-here-will-now') !! phrase('actions.coding-agents-here-already-check');
    result('INITIALISED', $message, project_changed => ?(@files || @said), :@files, :@said, |what-is-next(%intent, @said));
}

sub what-is-next(%intent, @said --> Hash) {
    return %( command => 'srcpans find "what you want to do"', next => { action => 'find' }, note => phrase('actions.iz4-comes-later') ) if (%intent<code> // '') eq 'TOOL_UNAVAILABLE';
    return %( command => 'srcpans find "what you want to do"', next => { action => 'find' } ) if %intent<valid>;
    return %( command => 'iz4 add', next => { action => 'add-promise', human_input => ['promise'] } ) if @said;
    %( command => 'iz4 init', next => { action => 'init', human_input => <purpose people namespace>.Array } );
}

#| Hand a person's words to iz4.  None given is fine; some but not all is not.
method !say-what-it-is-for(--> List) {
    my @missing = <purpose people namespace>.grep({ not $!asked.flag($_) });
    return () if @missing == 3;
    stop-with(
        'IZ4_REQUIRED',
        phrase('actions.a-person-says-what', missing => @missing.map('--' ~ *).join(', ')),
        next => { action => 'init', human_input => @missing.Array },
    ) if @missing;
    stop-with('TOOL_UNAVAILABLE', phrase('project.the-iz4-tool')) without on-path('iz4');

    my %ended = run-bounded(
        ['iz4', 'init', "--for-what={$!asked.flag('purpose')}", "--for-who={$!asked.flag('people')}", "--namespace={$!asked.flag('namespace')}"],
        '',
        seconds => IZ4-SECONDS,
        cwd     => $.project.folder,
    );
    stop-with('TOOL_UNAVAILABLE', phrase('actions.iz4-could-not-start', why => (%ended<err>.lines.head // 'run iz4 init'))) if %ended<exit>;
    %ended<out>.lines.grep(*.contains('✓')).map(*.trim).List;
}

method refresh() {
    my $catalogue = SRCPANS::Catalogue.from-index(self!public-document('index.json', 'the index', phrase('actions.the-one-kept-here-still')));
    my %signed    = self!signature-of-the-index($catalogue.index);
    write-json(private-folder('index').add('index.json'), $catalogue.index);
    keep-snapshot(%signed) if %signed<number>;
    result(
        'REFRESHED',
        phrase('actions.the-index-is-revision', revision => $catalogue.revision),
        revision => $catalogue.revision,
        recipes  => +$catalogue.recipes,
        signature => %signed<signature>,
    );
}

#| Asked for only where somebody is trusted to sign the catalogue.  Where
#| nobody is, it is said that no signature was looked at.
method !signature-of-the-index(%index --> Hash) {
    my $trust = SRCPANS::Signing::Trust.load(project => $*CWD);
    return %( signature => 'not_checked' ) unless $trust.expects('catalogue');
    my %bundle = self!public-document('index-signature.json', 'the index’s signature', phrase('actions.the-one-kept-here-still'));
    checked-snapshot(%index, canonical(%bundle), :$trust);
}

#| One whole public document from the site.  Nothing about this project is in
#| the question.
method !public-document(Str $name, Str $what, Str $so --> Hash) {
    stop-with('INVALID_ARGUMENT', phrase('actions.offline-says-not-to-use', command => $!asked.command)) if $!asked.flag('offline');
    my $site  = ($!asked.flag('site') // 'https://srcpans.com').subst(/ '/' $ /, '');
    stop-with('INVALID_ARGUMENT', phrase('actions.an-address-starts-with-https')) unless is-safe-to-ask($site);
    my %ended = run-bounded(['curl', '-sSf', '--max-filesize', ~MAX-DOCUMENT-BYTES, '--', "$site/v1/$name"], '', seconds => 60);
    stop-with('UNASSESSED', phrase('actions.could-not-be-fetched-from', what => $what.tc, :$site, :$so)) if %ended<exit>;
    read-json(%ended<out>, :$what);
}

#| What has happened to the original software: a flaw stops a build that
#| asks, a new version only informs, and not knowing is said to be so.
method alerts() {
    my %list = self!public-document('alerts.json', 'the alerts', phrase('actions.so-nothing-is-known-about'));
    must-be-an-alert-list(%list);
    my @operations = standing-against($.project.lock, %list);
    my &standing   = -> *@wanted { @operations.grep(*<standing> eq any(@wanted)).elems };
    my %facts      = operations => @operations.Array;

    return %(
        |result('FLAW_FOUND', phrase('actions.of-operations-come-from-software', mark => standing('flaw'), count => +@operations), |%facts),
        ok => False,
    ) if standing('flaw');
    return %(
        |result('UNASSESSED', phrase('actions.of-operations-have-not-been', mark => standing('not-checked'), count => +@operations), |%facts),
        ok => False,
    ) if standing('not-checked');
    return result('ALERTS_FOUND', phrase('actions.the-original-software-has-changed'), |%facts) if standing('withdrawn', 'new-version');
    result('NO_ALERTS', @operations ?? phrase('actions.no-alerts-for-what') !! phrase('actions.nothing-from-srcpans'), |%facts);
}

method export() {
    my $name     = $!asked.word('operation');
    my $binding  = $.project.binding($name) // stop-with('UNKNOWN_BINDING', phrase('actions.is-not-in-use-here', :$name));
    my %provider = $binding<provider>;
    stop-with('INVALID_ARGUMENT', phrase('actions.still-uses-bring-it-home', :$name, title => %provider<title>)) if %provider<kind> ne 'local';
    my $into = $!asked.needed-flag('into').IO;
    stop-with('INVALID_ARGUMENT', phrase('actions.is-already-there-choose', :$into)) if $into.e;

    my %files = exported-files($.project, $name, $binding);
    write-whole($into.add($_), %files{$_}) for %files.keys;
    result('EXPORTED', phrase('actions.exported', :$name, :$into), files => %files.keys.sort.Array);
}

#| Nothing here leaves: it is made to be read, and a person sends it.
#| Another language has it and Raku does not: take the part that matters, with
#| its author's name on it, and write it again.
method port() {
    return self!port-as-it-stands($!asked.words[1] // '') if ($!asked.words[0] // '') eq 'check';
    my $name = $!asked.word('name');
    my $to   = self!written-in($!asked.flag('for') // 'raku');
    stop-with('INVALID_ARGUMENT', phrase('port.not-a-name', :$name)) unless $name ~~ / ^ <[a..z]> <[a..z 0..9]>* ['-' <[a..z 0..9]>+]* $ /;
    stop-with('INVALID_ARGUMENT', phrase('port.already-there', :$name, language => %LANGUAGE-NAMES{$to})) if self!is-there-in($name, $to);

    my %origin = essential-part($!asked.needed-flag('from'), $.project.policy, offline => so $!asked.flag('offline'));
    my $folder = ($!asked.flag('into') // $name).IO;
    my %files  = lay-out-port($name, %origin, $folder, :$to);
    my $symbols = %origin<parts>.map(*<symbol>).join(', ');
    result('PORT_STARTED', phrase('port.started', :$folder, :$symbols, language => %origin<language>, licence => %origin<licence>), folder => ~$folder, files => %files.keys.sort.Array,
        :$to, origin => %origin.grep(*.key ne 'text' | 'notice').hash, style => style-here(), ai_reading => phrase('port.not-for-a-model'));
}

#| The languages srcpans carries code of its own in.
method !written-in(Str $said --> Str) {
    my $to = self.language($said);
    has-a-kit-in($to) ?? $to !! stop-with('INVALID_ARGUMENT', phrase('port.not-in-that', language => %LANGUAGE-NAMES{$to}));
}

method !is-there-in(Str $name, Str $to --> Bool) {
    my $recipe = $.catalogue.recipe($name) // return False;
    so $recipe<targets>{$to};
}

method !port-as-it-stands(Str $said) {
    my %port = port-in($said.IO);
    check-credit(%port);
    my $name = %port<recipe><slug>;
    my @left = left-to-say(%port);
    stop-with('PORT_UNFINISHED', phrase('port.still-to-say', left => @left.join(', ')), left => @left.Array) if @left;

    my @checks  = checks-on(%port);
    my $overall = overall(@checks);
    my %about   = :$name, to => %port<to>, style => style-here(), folder => $said, checks => @checks.Array, licence => %port<origin><licence>, send => CONTRIBUTIONS-GO-TO;
    given $overall {
        when 'pass' { result('PORT_READY', phrase('port.ready', :$name, language => %LANGUAGE-NAMES{%port<to>}), |%about) }
        when 'fail' { %( |result('PROMISE_FAILED', phrase('port.not-yet', :$name), |%about), :!ok ) }
        default     { %( |result('UNASSESSED', phrase('port.not-known', :$name), |%about), :!ok ) }
    }
}

method contribute() {
    return self!may-it-leave($!asked.words[1] // '') if ($!asked.words[0] // '') eq 'check';
    my $name    = $!asked.word('operation');
    my $binding = $.project.binding($name) // stop-with('UNKNOWN_BINDING', phrase('actions.is-not-in-use-here', :$name));
    stop-with('INVALID_ARGUMENT', phrase('contribution.is-not-ours', :$name, title => $binding<provider><title>)) if $binding<provider><kind> ne 'local';
    my $into    = $!asked.needed-flag('into').IO;
    stop-with('INVALID_ARGUMENT', phrase('actions.is-already-there-choose', :$into)) if $into.e;

    my %files = contribution($.project, $.catalogue, $name, $binding, module => ($!asked.flag('module') // Str));
    write-whole($into.add($_), %files{$_}) for %files.keys;
    result('CONTRIBUTION_MADE', phrase('contribution.made', folder => ~$into), id => digest-of-files(%files), folder => ~$into, files => %files.keys.sort.Array);
}

method !may-it-leave(Str $folder) {
    stop-with('INVALID_ARGUMENT', phrase('contribution.not-one', folder => $folder || '?')) unless $folder and $folder.IO.d;
    my %agreed = agreed-to-leave($.project, $folder.IO);
    result('MAY_LEAVE', phrase('contribution.agreed', by => %agreed<by>), |%agreed, send => CONTRIBUTIONS-GO-TO);
}

#| Everything the next person needs: the code, its promise, its tests, and
#| where it came from.
sub exported-files($project, Str $name, $binding --> Hash) {
    my %provider = $binding<provider>;
    my @tests    = $project.tests-naming($binding<promise><consumer>);
    %(
        %provider<file> => $project.folder.add(%provider<file>).slurp,
        'IZ4'           => $project.folder.add('IZ4').slurp,
        'NOTICE'        => "$name\nLicence: {$binding<rights><licence>}\n{$binding<rights><licence_url>}\n\n{$binding<rights><notice>}\n",
        'ORIGIN.json'   => pretty-json({
            binding  => $name,
            recipe   => $binding<recipe>,
            release  => $binding<release>,
            promise  => $binding<promise>,
            digest   => %provider<digest>,
            replaced => $binding<replaced>,
        }) ~ "\n",
        |@tests.map({ $_ => $project.folder.add($_).slurp }),
    );
}

method update() {
    stop-with('INVALID_ARGUMENT', phrase('actions.offline-says-not-to-use', command => 'update')) if $!asked.flag('offline');
    my %ended = SRCPANS::Update.new(file => own-file(), version => VERSION).run;
    my $code  = %ended<happened> eq 'updated' ?? 'UPDATED' !! 'SHOWN';
    result($code, words-for-an-update(%ended), |%ended);
}

sub words-for-an-update(%ended --> Str) {
    given %ended<happened> {
        when 'updated' { phrase('update.updated', latest => %ended<latest>) }
        when 'kept'    { phrase('update.kept', latest => %ended<latest>) }
        default        { phrase('update.already-latest', latest => %ended<latest>) }
    }
}

method version() { result('SHOWN', "srcpans {VERSION}", version => VERSION, revision => $.catalogue.revision) }

sub how-things-stand(Int $drifted, Int $all --> Str) {
    return phrase('actions.nothing-from-srcpans') unless $all;
    return phrase('actions.of-operations-need-looking-at', count => $drifted, total => $all) if $drifted;
    phrase('actions.operation-in-use-as-approved', count => $all, s => $all == 1 ?? '' !! 's');
}

#| Over https, or a site on this very machine.
sub is-safe-to-ask(Str $site --> Bool) {
    return True if $site.starts-with('https://');
    so $site ~~ / ^ 'http://' [localhost | '127.0.0.1'] [':' \d+]? $ /;
}
