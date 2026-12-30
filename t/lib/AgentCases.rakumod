# Copyright Nige Ltd. Author: Nigel Hamilton.
# One situation from fixtures/agent-cases.json, met through the real command:
# its code, its exit code, and whether anything in use changed.
use v6.d;
use Test;
use JSON::Fast;
use Disposable;

my constant REPO = $?FILE.IO.parent.parent.parent;

my %cases    = from-json(REPO.add('t/fixtures/agent-cases.json').slurp)<cases>.map({ .<id> => $_ });
our $promise is export = 'every-order.dispatch.example';
our @plan is export = 'plan', 'batch-orders@1', '--for', 'raku', '--as', 'order-batches', '--promise', $promise;
my @projects;
sub remove-projects() is export { .remove for @projects }

sub project(Bool :$with-intent = True, Bool :$tested = True) is export {
    my $made = Disposable.make(:repo(REPO), :$with-intent);
    $made.test-promise('order-batches', $promise) if $with-intent and $tested;
    @projects.push($made);
    $made;
}

my %seen;
sub meets(Str $id, $project, *@words, :%env = {}) is export {
    my %wanted = %cases{$id}<expect>;
    my $before = $project.lock-text;
    my %ran    = $project.srcpans(|@words, :%env);
    subtest $id => {
        is %ran<code>, %wanted<code>, 'the code' or diag %ran<out> ~ %ran<err>;
        is %ran<exit>, %wanted<exit>, 'the exit code';
        is ($project.lock-text ne $before), %wanted<active_binding_changed>, 'whether what runs changed';
        is %ran<document><ok>, %wanted<exit> == 0, 'ok says the same';
        nok %ran<out>.contains("\e["), 'one plain document';
    }
    %seen{$id} = True;
    %ran<document>;
}

#| Between them, the two files that use this meet every situation.
sub met-exactly(*@expected) is export {
    is-deeply %seen.keys.sort.List, @expected.sort.List, 'these situations were met';
}

sub every-case(--> List) is export { %cases.keys.sort.List }
