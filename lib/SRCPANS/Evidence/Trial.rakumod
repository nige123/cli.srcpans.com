# Copyright Nige Ltd. Author: Nigel Hamilton.
# Tries a provider and says exactly what was found.  Agreeing with an old
# library is worth knowing; keeping the promise is what is required.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Contract;
use SRCPANS::Provider::Adapter;
use SRCPANS::Evidence::Cases;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Evidence::Trial;

has SRCPANS::Contract $.contract is required;
has %.cases;                       # { cases, invalid } from the recipe
has %.provider is required;        # the candidate
has IO::Path $.project;            # where its local code is, when it has some
has IO::Path $.artefact;
has &.answering;                   # how to ask it, when it is in no catalogue yet

#| Run every check there is and list each with its outcome.
method checks(:$reference --> List) {
    if $!contract.effects {
        stop-with('LIVE_EFFECT', phrase('checks.does-something-to-the-world', operation => $!contract.selector));
    }
    (self!conformance, self!refusals, self!guarantees, |self!comparison($reference)).List;
}

method !answers(@many) {
    return &!answering(@many) if &!answering;
    answers-from(%!provider, @many, |(project => $_ with $!project), |(artefact => $_ with $!artefact));
}

#| The recipe's own examples, whose answers were worked out independently.
method !conformance(--> Hash) {
    my @cases = (%!cases<cases> // []).list;
    return omitted('conformance', phrase('checks.this-recipe-has-no-cases')) unless @cases;
    my @answers = self!answers(@cases.map(*<inputs>).Array);
    my @wrong   = (@cases Z @answers).grep(-> ($case, $answer) { not same($answer<result>, $case<expected>) });
    outcome-of('conformance', +@cases, +@wrong, discrepancy => @wrong ?? self!discrepancy(|@wrong.head) !! Nil);
}

#| Wrong inputs are refused by the contract, or by the provider when only
#| it can tell.
method !refusals(--> Hash) {
    my @invalid = (%!cases<invalid> // []).list;
    return omitted('refusals', phrase('checks.this-recipe-lists-no-invalid'), :!required) unless @invalid;
    my @wrong = @invalid.grep({ self!code-for(.<inputs>) ne .<error> });
    outcome-of(
        'refusals',
        +@invalid,
        +@wrong,
        discrepancy => @wrong ?? %( words => phrase('checks.was-not-refused-as', id => @wrong[0]<id>, error => @wrong[0]<error>) ) !! Nil,
    );
}

method !code-for(@inputs --> Str) {
    my @taken = $!contract.take-inputs(@inputs);
    CATCH { when X::SRCPANS { return .code } }
    self!answers([@taken.Array,])[0]<error> // 'accepted';
}

method !guarantees(--> Hash) {
    my @many = made-up-inputs($!contract);
    return omitted('guarantees', phrase('checks.this-contract-names-no-guarantee'), :!required) unless @many;
    my @answers = self!answers(@many);
    my @wrong   = (@many Z @answers).grep(-> ($inputs, $answer) { broken($!contract, $inputs, $answer) });
    outcome-of(
        'guarantees',
        +@many,
        +@wrong,
        seed        => RANDOM-SEED,
        discrepancy => @wrong ?? self!discrepancy(%( inputs => @wrong[0][0], id => 'made up' ), @wrong[0][1]) !! Nil,
    );
}

#| Side by side with what is in use, or the recipe's reference.  Where they
#| differ and only the other breaks the promise, that is a defect fixed.
method !comparison($reference --> List) {
    without $reference { return (omitted('comparison', phrase('checks.there-is-nothing-to-compare'), :!required),) }
    return (omitted('comparison', $reference<unavailable>, :!required),) if $reference<unavailable>;

    my @many   = |(%!cases<cases> // []).map(*<inputs>), |made-up-inputs($!contract);
    my @theirs = answers-from($reference<provider>, @many, |($reference<where> // {}));
    my @ours   = self!answers(@many);
    my @apart  = (^@many).grep({ not same(@ours[$_]<result>, @theirs[$_]<result>) });
    my $fixed  = +@apart.grep({ broken($!contract, @many[$_], @theirs[$_]) and not broken($!contract, @many[$_], @ours[$_]) });
    (%(
        name => 'comparison', required => False, passed => @many - @apart, failed => +@apart,
        outcome => @apart ?? 'differs' !! 'pass', with => $reference<provider><id>, fixes => $fixed,
        first_difference => @apart ?? %( inputs => @many[@apart[0]], ours => @ours[@apart[0]], theirs => @theirs[@apart[0]] ) !! Nil,
    ),);
}

sub same($a, $b --> Bool) { $a.defined and canonical($a) eq canonical($b) }

sub broken($contract, @inputs, %answer --> Bool) {
    return True if %answer<error> or not %answer<result>.defined;
    so $contract.broken-guarantees(@inputs, %answer<result>);
}

#| The smallest thing a person needs to see to believe it.
method !discrepancy(%case, %answer --> Hash) {
    my $broken = %answer<result>.defined ?? $!contract.broken-guarantees(%case<inputs>, %answer<result>)[0] !! Nil;
    %(
        case => %case<id>, inputs => %case<inputs>, expected => %case<expected> // Nil, got => %answer<result> // %answer<message>,
        words => $broken<words> // %answer<message> // phrase('checks.the-answer'),
    );
}

sub outcome-of(Str $name, Int $tried, Int $wrong, *%more --> Hash) {
    %( :$name, required => True, passed => $tried - $wrong, failed => $wrong, outcome => $wrong ?? 'fail' !! 'pass', |%more );
}

sub omitted(Str $name, Str $why, Bool :$required = True --> Hash) is export {
    %( :$name, :$required, passed => 0, failed => 0, outcome => 'unassessed', :$why );
}

#| One word for all the checks.  A required check that did not run is never
#| a pass, and neither is one where tests fail: 'limited' says they failed
#| before, the same way, and that a person has to decide.
sub overall(@checks --> Str) is export {
    my @needed = @checks.grep(*<required>);
    return 'fail'       if @needed.first(*<outcome> eq 'fail');
    return 'unassessed' if not @needed or @needed.first(*<outcome> ne 'pass' | 'limited');
    return 'limited'    if @needed.first(*<outcome> eq 'limited');
    'pass';
}
