# Copyright Nige Ltd. Author: Nigel Hamilton.
# A throwaway project to adopt things in, with a fixture reviewer whose key
# is made for the test and belongs to nobody.
use v6.d;
use JSON::Fast;
use Command;

unit class Disposable;

has IO::Path $.root is required;
has IO::Path $.repo is required;       # the srcpans checkout under test

method folder(--> IO::Path)    { $!root.add('a project') }       # a space, as real paths have
method home(--> IO::Path)      { $!root.add('home') }
method reviewers(--> IO::Path) { $!root.add('reviewers') }

method make(IO::Path :$repo!, Str :$namespace = 'dispatch.example', Str :$promise = 'every-order', Bool :$with-intent = True) {
    my $root = $*TMPDIR.add("srcpans-test-{$*PID}-{(^1_000_000_000).pick}");
    my $made = self.new(:$root, :$repo);
    .mkdir for $root, $made.folder, $made.home;
    $made.shell('git', 'init', '-q', '-b', 'main', '.');
    $made.shell('git', 'config', $_[0], $_[1]) for (<user.name Fixture>, <user.email fixture@example.test>, <commit.gpgsign false>);
    $made.shell('git', 'config', 'core.hooksPath', '/dev/null');
    $made.make-reviewer;
    $made.keep-artefacts;
    $made.start-from-template($namespace, $promise) if $with-intent;
    $made.commit('A disposable project');
    $made;
}

#| The real iz4 writes each kind of project once for each of its versions;
#| after that a test starts from a copy of what it wrote.
method start-from-template(Str $namespace, Str $promise) {
    my $version   = run(<iz4 version>, :out).out.slurp(:close).trim.subst(/<-[\w.]>+/, '-', :g);
    my $templates = $*HOME.add('.local/share/srcpans-dev/templates');
    my $template  = $templates.add("$version-$promise.$namespace");
    unless $template.d {
        self.say-what-it-is-for($namespace, $promise);
        my $beside = $templates.add(".making-$*PID-{(^1_000_000_000).pick}");
        $beside.mkdir;
        $.folder.add($_).copy($beside.add($_)) for <IZ4 AGENTS.md>;
        $beside.rename($template) unless $template.d;
        return;
    }
    .copy($.folder.add(.basename)) for $template.dir;
}

method say-what-it-is-for(Str $namespace, Str $promise) {
    self.shell('iz4', 'init', '--for-what=Send every order out.', '--for-who=People waiting for their orders.', "--namespace=$namespace");
    self.shell('git', 'config', 'core.hooksPath', '/dev/null');
    self.shell(
        'iz4',
        'add',
        'promise',
        'Every order leaves exactly once and in order, including the last few.',
        '--when=orders are split into batches',
        '--protects=the person whose order is last',
        "--name=$promise",
    );
    self.shell('iz4', 'establish', $promise);
}

#| A key for a reviewer who exists only in this test.
method make-reviewer() {
    self.shell('ssh-keygen', '-q', '-t', 'ed25519', '-N', '', '-C', 'fixture reviewer', '-f', $!root.add('reviewer-key').Str);
    $.reviewers.spurt("reviewer@example.test {$!root.add('reviewer-key.pub').slurp}");
}

#| Upstream releases already on this machine are linked in, not fetched.
method keep-artefacts() {
    my $kept = $*HOME.add('.local/share/srcpans-dev/home/artefacts');
    return unless $kept.d;
    $.home.add('artefacts').mkdir;
    $_.symlink($.home.add('artefacts').add(.basename)) for $kept.dir;
}

method write(Str $name, Str $text) { my $file = $.folder.add($name); $file.parent.mkdir; $file.spurt($text) }

#| The linked test a project writes for its own promise.
method test-promise(Str $operation, Str $promise) {
    self.write("t/{$promise.split('.')[0]}.rakutest", qq:to/TEST/);
    # INVARIANT $promise
    use Test;
    use srcpans;
    my &batches = mixin '$operation', :iz4<$promise>;
    my \@orders  = '07', 'A', '07', 'B', '4', 'C', '6';
    my \@groups  = batches(\@orders, 3);
    is-deeply \@groups.map(*.elems).List, (3, 3, 1), 'seven orders make 3, 3 and 1';
    is-deeply \@groups.map(*.Slip).List, \@orders.List, 'every order is there, once and in order';
    done-testing;
    TEST
    self.commit("Test $promise");
}

method commit(Str $words) { self.shell('git', 'add', '-A'); self.shell('git', 'commit', '-q', '--no-verify', '--allow-empty', '-m', $words) }

method shell(*@command) {
    my $ran = run |@command, :cwd($.folder), :out, :err, :in, :env(self.environment);
    $ran.in.close;
    my $said = $ran.out.slurp(:close) ~ $ran.err.slurp(:close);
    die "@command[] stopped: $said" if $ran.exitcode;
    $said;
}

#| Git tells a hook's children which repository they are in.  A throwaway
#| project must never take that for its own.
method environment(*%more --> Hash) {
    %(
        |%*ENV.grep({ not .key.starts-with('GIT_') }).hash,
        RAKULIB           => "file#{$!repo},{%*ENV<RAKULIB> // ''}",
        SRCPANS_HOME      => $.home.Str,
        SRCPANS_REVIEWERS => $.reviewers.Str,
        |%more,
    );
}

#| Run the real command as a program would, from another folder.
method srcpans(*@words, :%env = {}, Bool :$json = True --> Hash) {
    my $ran = run |srcpans-command($!repo), |@words, |('--json' if $json), '--project', $.folder.Str,
                  :cwd($!root), :out, :err, :env(self.environment(|%env));
    my $out = $ran.out.slurp(:close);
    my $err = $ran.err.slurp(:close);
    my $document = $json ?? (try from-json($out)) !! Nil;
    %( exit => $ran.exitcode, :$out, :$err, :$document, code => $document<code> // '', );
}

#| The fixture reviewer says yes, as a person would: a signed tag.
method approve(Str $change, Str :$key = 'reviewer-key', Str :$saying = $change, Str :$also) {
    self.shell('git', '-c', 'gpg.format=ssh', '-c', "user.signingkey={$!root.add($key)}", 'tag', '-f', '-s', "srcpans/{$change.substr(0, 16)}", '-m', "srcpans change: $saying", |('-m', $also if $also));
}

#| Plan, prepare, test, review, approve and accept, as one step.
method adopt(Str $recipe, Str $operation, Str $promise, *@more --> Hash) {
    my %plan = self.srcpans('plan', $recipe, '--for', 'raku', '--as', $operation, '--promise', $promise, |@more);
    return %plan if %plan<exit>;
    my %ready = self.srcpans('prepare', $operation, '--plan', %plan<document><id>);
    return %ready if %ready<exit>;
    self.settle($operation);
}

method settle(Str $operation --> Hash) {
    my %tested = self.srcpans('test', $operation);
    return %tested if %tested<exit>;
    my %review = self.srcpans('review', $operation);
    return %review if %review<exit>;
    self.approve(%review<document><change>);
    self.srcpans('accept', %review<document><change>);
}

method lock-text(--> Str) { my $lock = $.folder.add('srcpans.lock'); $lock.f ?? $lock.slurp !! '' }

#| Only ever the folder this test made.
method remove() { run 'rm', '-rf', '--', $!root.Str if $!root.basename.starts-with('srcpans-test-') }
