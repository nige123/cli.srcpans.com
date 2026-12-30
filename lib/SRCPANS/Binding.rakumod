# Copyright Nige Ltd. Author: Nigel Hamilton.
# From a local name to the approved provider, using only what is on this
# machine: the lock, the project's files and the kept upstream releases.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Contract;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Provider::Adapter;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Binding;

#| The approved operation, as something to call.
sub bind-operation(Str $name, Str :$iz4!, IO::Path :$project!, :%effects --> Callable) is export {
    my %binding = approved-binding($project, $name);
    unless %binding<promise><consumer> eq $iz4 {
        stop-with('PROMISE_MISMATCH', phrase('checks.was-approved-under-not', :$name, consumer => %binding<promise><consumer>, :$iz4));
    }
    operation-from(%binding, :$project, :%effects);
}

sub approved-binding(IO::Path $project, Str $name --> Hash) is export {
    my $lock = $project.add('srcpans.lock');
    stop-with('UNKNOWN_BINDING', phrase('checks.is-not-approved-here-there', :$name, :$project), binding => $name) unless $lock.f;
    my %lock = read-json-file($lock);
    stop-with(
        'UNSUPPORTED_CONTRACT',
        phrase('checks.this-srcpans-cannot-read', schema => (%lock<schema> // 'nothing')),
    ) unless (%lock<schema> // '') eq 'srcpans.lock/1';
    %lock<bindings>{$name}
        // stop-with('UNKNOWN_BINDING', phrase('checks.is-not-approved-here-plan', :$name), binding => $name);
}

#| Check the inputs, call the one provider once, check what came back.
sub operation-from(%binding, IO::Path :$project, :%effects --> Callable) is export {
    my %provider = %binding<provider>;
    my $contract = SRCPANS::Contract.from-record(%binding<contract>);
    check-adapter-is-the-approved-one(%provider);
    my &provider = routine-for(%provider, :$project, |kept-release(%provider), :%effects);

    -> |given {
        my @inputs = $contract.take-inputs(given.list);
        as-a-caller-expects($contract.take-output(call-provider(&provider, @inputs)));
    }
}

#| A list comes back as a list, so `my @pages = pages(@ids, 3)` is the pages.
sub as-a-caller-expects($result) { $result ~~ Positional ?? $result.list !! $result }

sub check-adapter-is-the-approved-one(%provider) {
    my $now = adapter-identity(%provider<adapter>);
    return if (%provider<adapter_identity> // $now) eq $now;
    stop-with('PROVIDER_CHANGED', phrase('checks.the-adapter-for-changed-since', id => %provider<id>));
}

sub call-provider(&provider, @inputs) {
    CATCH {
        when X::SRCPANS { .rethrow }
        default         { stop-with('ADAPTER_FAILED', phrase('checks.the-provider-stopped', message => .message)) }
    }
    provider(|@inputs);
}

#| A bridge runs the exact release that was approved, from this machine.
sub kept-release(%provider) {
    return \() unless %provider<artefact>;
    \(artefact => kept-artefact(%provider<artefact>));
}
