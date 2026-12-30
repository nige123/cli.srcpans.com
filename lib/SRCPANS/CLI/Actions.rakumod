# Copyright Nige Ltd. Author: Nigel Hamilton.
# What each command does.  Each gives back one result, the same for every
# reader; nothing here prints.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Words;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Catalogue;
use SRCPANS::Catalogue::Records;
use SRCPANS::Project;
use SRCPANS::Project::Agents;
use SRCPANS::Project::Alerts;
use SRCPANS::Project::Intent;
use SRCPANS::Provider::Local;
use SRCPANS::Provider::Worker;
use SRCPANS::Change::Accept;
use SRCPANS::Change::Authority;
use SRCPANS::Change::Examine;
use SRCPANS::Change::Inhouse;
use SRCPANS::Change::Plan;
use SRCPANS::Change::Prepare;
use SRCPANS::Change::Retire;
use SRCPANS::Change::Review;
use SRCPANS::Rights;

unit class SRCPANS::CLI::Actions;

has $.asked is required;
has $!catalogue;
has $!project;

constant VERSION is export = '0.1.0';

method catalogue() { $!catalogue //= SRCPANS::Catalogue.load(|(from => $_ with $!asked.flag('catalogue') // %*ENV<SRCPANS_CATALOGUE>)) }
method project()   { $!project //= SRCPANS::Project.at($!asked.flag('project') // $*CWD) }

sub result(Str $code, Str $message, Bool :$project_changed = False, *%more --> Hash) {
    %( schema => 'srcpans.result/1', ok => True, :$code, :$message, :$project_changed, |%more );
}

method language($value --> Str) {
    my $language = $value.lc;
    return $language if $language eq any(PANS);
    stop-with('INVALID_ARGUMENT', "There is no $value pan. The pans are {PANS.join(', ')}.");
}

# ---- Look

method find() {
    my $query    = $!asked.words.join(' ') || $!asked.word('question');
    my $all      = so $!asked.flag('all');
    my $language = $!asked.flag('for') ?? self.language($!asked.flag('for')) !! Str;
    my @found    = $.catalogue.find($query, target => $language, from => $!asked.flag('from') // Str, :$all);
    my @recipes  = @found.map({ found-record($.catalogue, $_, |(language => $_ with $language)) });
    result('FOUND', @recipes ?? "{+@recipes} recipe{'s' if @recipes != 1} for “$query”" !! "Nothing here for “$query” yet",
        :$query, target => $language, recipes => @recipes.Array, revision => $.catalogue.revision);
}

method show() {
    my %recipe = $.catalogue.wanted-recipe($!asked.word('recipe'));
    result('SHOWN', %recipe<title>, |recipe-record($.catalogue, %recipe, |($!asked.flag('for') ?? (language => self.language($!asked.flag('for'))) !! ())));
}

method prompt() {
    my $slug     = $!asked.words[0];
    my $language = self.language($!asked.flag('for') // 'raku');
    my $text     = $slug.defined ?? check-this-first($.catalogue.wanted-recipe($slug), %LANGUAGE-NAMES{$language}) !! CHECK-FIRST;
    result('SHOWN', CALL-TO-ACTION, prompt => $text, keep_in => <CLAUDE.md AGENTS.md>.Array);
}

# ---- Adopt

method status() {
    my $project  = $.project;
    my %intent   = ask-iz4-kindly($project.folder);
    my %lock     = $project.lock;
    my @bindings = %lock<bindings>.sort(*.key).map({ self!standing-of-binding(.key, .value, %intent) });
    my @drifted  = @bindings.grep(*<drift>);
    result('STATUS_OK', @drifted ?? "{+@drifted} of {+@bindings} operations need looking at" !! @bindings ?? "{+@bindings} operation{'s' if @bindings != 1} in use, as approved" !! 'Nothing from srcpans is in use here yet',
        intent => %intent, bindings => @bindings.Array, runtimes => runtimes-in-use(%lock), next => next-for(%intent, @bindings));
}

sub ask-iz4-kindly(IO::Path $folder --> Hash) {
    my %found = governing-intent($folder);
    return %( present => True, valid => True, |(%found<file namespace sha256>:p), promises => own-promises(%found).map({ %( id => .<id>, digest => .<digest> ) }).Array );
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
        my $promise = (%intent<promises> // []).first(*<id> eq %binding<promise><consumer>);
        take 'its promise is gone from the IZ4'       if %intent<valid> and not $promise;
        take 'its promise has been reworded'          if $promise and $promise<digest> ne %binding<promise><consumer_digest>;
        take 'no test names its promise any more'     unless $.project.tests-naming(%binding<promise><consumer>);
        take $_ with self!provider-drift(%provider);
    };
    my $home = %provider<kind> ne 'local' && 'raku' ne %provider<language> && self!has-native-way(%binding<recipe>);
    %( :$name, recipe => "%binding<recipe>\@%binding<release>", provider => %provider<id>, title => %provider<title>, version => %provider<version>,
       kind => %provider<kind>, language => %provider<language>, promise => %binding<promise><consumer>, drift => @drift.Array,
       |(opportunity => 'inhouse' if $home) );
}

method !provider-drift(%provider) {
    if %provider<kind> eq 'local' {
        my $file = file-in-project($.project.folder, %provider<file>);
        return $file.f && digest-of-file($file) eq %provider<digest> ?? Nil !! "{%provider<file>} is not the code that was approved";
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
    %( |%plan, message => "%plan<recipe> for %plan<target>, as %plan<binding>" );
}

method prepare() {
    my $name = $!asked.word('operation');
    my $said = $!asked.needed-flag('plan');
    my %plan = $said.IO.f ?? checked-plan(read-json-file($said)) !! kept-plan($said);
    stop-with('INVALID_ARGUMENT', "That plan is for {%plan<binding>}, not $name.") if %plan<binding> ne $name;
    prepared($name, prepare-plan($.project, %plan, offline => so $!asked.flag('offline')));
}

sub prepared(Str $name, %candidate, Str :$code = 'PREPARED' --> Hash) {
    result($code, "$name is ready to test; the project is as it was", binding => $name, provider => %candidate<proposed><provider>, files => %candidate<files>.keys.sort.Array,
        candidate => digest-of(%candidate), next => { action => 'test', binding => $name });
}

method test() {
    my $name    = $!asked.word('operation');
    my $against = $!asked.flag('against') // 'locked';
    stop-with('INVALID_ARGUMENT', '--against takes locked or reference.') if $against ne 'locked' | 'reference';
    my %trial = examine($.project, $.catalogue, $name, :$against);
    judged(%trial, 'TESTED', "$name passed every check it needs", next => { action => 'review', binding => $name });
}

#| The same facts whatever the verdict; the verdict decides the code.
sub judged(%trial, Str $good, Str $words, *%more --> Hash) {
    my %facts = binding => %trial<binding>, promise => %trial<promise><consumer> // %trial<proposed><promise><consumer>, checks => %trial<checks>, |%more;
    given %trial<outcome> {
        when 'pass' { return result($good, $words, |%facts) }
        when 'fail' {
            my %bad = %trial<checks>.first({ .<required> and .<outcome> eq 'fail' });
            return %( |result('PROMISE_FAILED', "{%facts<promise>} would be broken: {%bad<discrepancy><words> // %bad<name>}", |%facts), ok => False, next => { action => 'repair' } );
        }
    }
    my %gap = %trial<checks>.first({ .<required> and .<outcome> ne 'pass' }) // {};
    %( |result('UNASSESSED', "Not everything could be checked: {%gap<why> // %gap<discrepancy><words> // %gap<name> // 'nothing ran'}", |%facts), ok => False, next => { action => 'test' } );
}

method review() {
    my $name   = $!asked.word('operation');
    my %change = review-candidate($.project, $name);
    my %lock   = $.project.lock;
    my %after  = |%lock, bindings => %( |%lock<bindings>, $name => %change<proposed> );
    judged(%change, 'REVIEW_READY', "$name is ready for a person to judge",
        change => %change<outcome> eq 'pass' ?? %change<id> !! Nil, previous => %change<previous>, proposed => %change<proposed>, patch => %change<patch_text>,
        in_use => %change<previous> ?? %change<previous><provider><title> !! Nil, runtimes_after => runtimes-in-use(%after), rights => %change<proposed><rights>,
        |(next => { action => 'approve', human_input => ['signature'], tag => tag-for(%change<id>), change => %change<id> } if %change<outcome> eq 'pass'));
}

# ---- Decide

method accept() {
    my %decision = accept-change($.project, $.catalogue, $!asked.word('change'));
    result('ACCEPTED', "%decision<binding> is in use, approved by %decision<reviewer>", :project_changed, |%decision, schema => 'srcpans.result/1', next => { action => 'commit', files => %decision<files> });
}

method rollback() {
    my %candidate = prepare-rollback($.project, $!asked.word('change'));
    prepared(%candidate<binding>, %candidate, code => 'ROLLBACK_READY');
}

method inhouse() {
    my $name = $!asked.word('operation');
    stop-with('INVALID_ARGUMENT', 'Only Raku can be brought home so far: --to raku.') if self.language($!asked.flag('to') // 'raku') ne 'raku';
    my $file = $!asked.flag('candidate');
    stop-with('INVALID_ARGUMENT', "There is no file $file.") if $file.defined and not $file.IO.f;
    prepared($name, bring-home($.project, $.catalogue, $name, module => $!asked.flag('module') // Str, source => ($file.defined ?? $file.IO.slurp !! Str), adapts => so $!asked.flag('adapts')));
}

method retire() {
    my $language = self.language($!asked.word('language'));
    check-can-retire($.project.lock, $language);
    result('RETIRABLE', "Nothing in use here needs {%LANGUAGE-NAMES{$language}}", runtime => $language);
}

# ---- Set up

#| Set a repository up: its agents check srcpans first, and a person says
#| what the project is for.  Nobody's words are made up for them.
method init() {
    my %intent = ask-iz4-kindly($.project.folder);
    stop-with('IZ4_INVALID', %intent<message>) if %intent<present> and not %intent<valid>;

    my @said    = %intent<valid> ?? () !! self!say-what-it-is-for();
    my @files   = install-for-agents($.project.folder);
    my $message = @files ?? 'Coding agents here will now check srcpans first' !! 'Coding agents here already check srcpans first';
    result('INITIALISED', $message, project_changed => ?(@files || @said), :@files, :@said, |what-is-next(%intent, @said));
}

sub what-is-next(%intent, @said --> Hash) {
    return %( command => 'srcpans find "what you want to do"', next => { action => 'find' } ) if %intent<valid>;
    return %( command => 'iz4 add', next => { action => 'add-promise', human_input => ['promise'] } ) if @said;
    %( command => 'iz4 init', next => { action => 'init', human_input => <purpose people namespace>.Array } );
}

#| Hand a person's words to iz4.  None given is fine; some but not all is not.
method !say-what-it-is-for(--> List) {
    my @missing = <purpose people namespace>.grep({ not $!asked.flag($_) });
    return () if @missing == 3;
    stop-with('IZ4_REQUIRED', "A person says what this is for: {@missing.map('--' ~ *).join(', ')}.", next => { action => 'init', human_input => @missing.Array }) if @missing;

    my %ended = run-bounded(['iz4', 'init', "--for-what={$!asked.flag('purpose')}", "--for-who={$!asked.flag('people')}", "--namespace={$!asked.flag('namespace')}"], '', seconds => IZ4-SECONDS, cwd => $.project.folder);
    stop-with('TOOL_UNAVAILABLE', "iz4 could not start the IZ4: {%ended<err>.lines.head // 'run iz4 init'}") if %ended<exit>;
    %ended<out>.lines.grep(*.contains('✓')).map(*.trim).List;
}

method refresh() {
    my $catalogue = SRCPANS::Catalogue.from-index(self!public-document('index.json', 'the index', 'The one kept here still works.'));
    write-json(private-folder('index').add('index.json'), $catalogue.index);
    result('REFRESHED', "The index is revision {$catalogue.revision}", revision => $catalogue.revision, recipes => +$catalogue.recipes);
}

#| One whole public document from the site.  Nothing about this project is in
#| the question.
method !public-document(Str $name, Str $what, Str $so --> Hash) {
    stop-with('INVALID_ARGUMENT', "--offline says not to use the network, and {$!asked.command} needs it.") if $!asked.flag('offline');
    my $site  = ($!asked.flag('site') // 'https://srcpans.com').subst(/ '/' $ /, '');
    stop-with('INVALID_ARGUMENT', 'An address starts with https://, or http://localhost for a site on this machine.') unless $site.starts-with('https://') or $site ~~ / ^ 'http://' [localhost | '127.0.0.1'] [':' \d+]? $ /;
    my %ended = run-bounded(['curl', '-sSf', '--max-filesize', ~MAX-DOCUMENT-BYTES, '--', "$site/v1/$name"], '', seconds => 60);
    stop-with('UNASSESSED', "{$what.tc} could not be fetched from $site. $so") if %ended<exit>;
    read-json(%ended<out>, :$what);
}

#| What has happened to the original software: a flaw stops a build that
#| asks, a new version only informs, and not knowing is said to be so.
method alerts() {
    my %list = self!public-document('alerts.json', 'the alerts', 'So nothing is known about what you use.');
    must-be-an-alert-list(%list);
    my @operations = standing-against($.project.lock, %list);
    my &standing   = -> *@wanted { @operations.grep(*<standing> eq any(@wanted)).elems };
    my %facts      = operations => @operations.Array;

    return %( |result('FLAW_FOUND', "{standing('flaw')} of {+@operations} operations come from software with a known flaw", |%facts), ok => False ) if standing('flaw');
    return %( |result('UNASSESSED', "{standing('not-checked')} of {+@operations} operations have not been checked lately", |%facts), ok => False ) if standing('not-checked');
    return result('ALERTS_FOUND', 'The original software has changed', |%facts) if standing('withdrawn', 'new-version');
    result('NO_ALERTS', @operations ?? 'No alerts for what is watched' !! 'Nothing from srcpans is in use here yet', |%facts);
}

method export() {
    my $name     = $!asked.word('operation');
    my $binding  = $.project.binding($name) // stop-with('UNKNOWN_BINDING', "$name is not in use here.");
    my %provider = $binding<provider>;
    stop-with('INVALID_ARGUMENT', "$name still uses {%provider<title>}. Bring it home first: srcpans inhouse $name --to raku") if %provider<kind> ne 'local';
    my $into = $!asked.needed-flag('into').IO;
    stop-with('INVALID_ARGUMENT', "$into is already there. Choose a new folder.") if $into.e;

    my %files = exported-files($.project, $name, $binding);
    write-whole($into.add($_), %files{$_}) for %files.keys;
    result('EXPORTED', "$name is an ordinary Raku module in $into", files => %files.keys.sort.Array);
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
        'ORIGIN.json'   => pretty-json({ binding => $name, recipe => $binding<recipe>, release => $binding<release>, promise => $binding<promise>, digest => %provider<digest>, replaced => $binding<replaced> }) ~ "\n",
        |@tests.map({ $_ => $project.folder.add($_).slurp }),
    );
}

method update()  { result('SHOWN', 'srcpans was installed with zef, so zef brings it up to date: zef upgrade srcpans', command => 'zef upgrade srcpans') }
method version() { result('SHOWN', "srcpans {VERSION}", version => VERSION, revision => $.catalogue.revision) }
