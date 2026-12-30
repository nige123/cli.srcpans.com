# Copyright Nige Ltd. Author: Nigel Hamilton.
# What one operation takes, gives back and guarantees, whoever provides it.
# Types here are the only shapes that cross a language boundary.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Contract;

has Str $.id is required;
has Int $.version is required;
has @.inputs;                 # each { name, type, error }
has %.output;                 # { name, type }
has @.guarantees;             # names of the checks in GUARANTEES, below
has @.effects;

method from-record(%record) {
    self.new(
        id         => %record<id>,
        version    => %record<version>,
        inputs     => %record<inputs>.list,
        output     => %record<output>.hash,
        guarantees => (%record<guarantees> // []).list,
        effects    => (%record<effects> // []).list,
    );
}

method selector(--> Str) { $!id ~ "\@" ~ $!version }

#| The arguments as plain values, or a refusal before any provider is called.
method take-inputs(@given --> List) {
    if @given != @!inputs {
        stop-with('INVALID_ARGUMENT', phrase('checks.takes-these-inputs', operation => self.selector, inputs => @!inputs.map(*<name>).join(', ')));
    }
    (@!inputs Z @given).map(-> (%port, $value) {
        plain(%port<type>, $value)
            // stop-with(%port<error> // 'INVALID_ARGUMENT', "{%port<name>} should be {in-words(%port<type>)}.");
    }).eager.List;                      # checked now, not when someone reads it
}

#| What the provider gave back, as plain values and in the agreed shape.
method take-output($given) {
    plain(%!output<type>, $given)
        // stop-with('ADAPTER_FAILED', phrase('checks.gave-back-something', operation => self.selector, type => in-words(%!output<type>)));
}

#| The guarantees this result breaks, each with what a person needs to see.
method broken-guarantees(@inputs, $output --> List) {
    @!guarantees.map({ guarantee($_, @inputs, $output) }).grep(*.defined).eager.List;
}

sub in-words(Str $type --> Str) {
    given $type {
        when 'strings'          { phrase('checks.a-finite-list-of-strings') }
        when 'positive-integer' { phrase('checks.a-whole-number-of-1') }
        when 'groups'           { phrase('checks.a-list-of-non-empty') }
        when 'records'          { phrase('checks.a-list-of-lists') }
        when 'text'             { 'text' }
        when 'map'              { 'named values' }
        when 'json'             { phrase('checks.any-plain-value') }
        when 'integer'          { phrase('checks.a-whole-number') }
        when 'boolean'          { phrase('checks.yes-or-no') }
        default                 { $type }
    }
}

# ---- Turning a value into its plain form.  Undefined means it does not fit.

multi plain('text', $v)             { $v ~~ Str:D ?? $v.Str !! Nil }
multi plain('map', $v)              { $v ~~ Associative:D ?? $v.hash !! Nil }
multi plain('json', $v)             { $v.defined ?? $v !! Nil }
multi plain('boolean', $v)          { $v ~~ Bool:D ?? $v !! Nil }
multi plain('integer', $v)          { is-whole-number($v) ?? $v.Int !! Nil }
multi plain('positive-integer', $v) { is-whole-number($v) && $v > 0 ?? $v.Int !! Nil }
multi plain('strings', $v)          { is-a-list($v) ?? all-strings($v) !! Nil }
multi plain('records', $v)          { is-a-list($v) ?? lists-of-strings($v) !! Nil }

multi plain('groups', $v) {
    my $groups = plain('records', $v);
    return Nil without $groups;
    $groups.first(*.elems == 0).defined ?? Nil !! $groups;
}

multi plain($type, $) { stop-with('UNSUPPORTED_CONTRACT', phrase('checks.this-srcpans-does-not-know', :$type)) }

#| True and "3" both act like numbers in Raku; neither is a size.
sub is-whole-number($v --> Bool) { $v ~~ Int:D and $v !~~ Bool and $v !~~ Str }

#| Lazy means it may never end, so it is refused rather than waited for.
sub is-a-list($v --> Bool) {
    return False unless $v ~~ Positional:D | Seq:D;
    not $v.is-lazy;
}

sub all-strings($v) {
    my @items = $v.list;
    return Nil if @items > MAX-ITEMS;
    return Nil if @items.first({ $_ !~~ Str:D }, :k).defined;
    @items.map(*.Str).Array;
}

sub lists-of-strings($v) {
    my @lists;
    for $v.list -> $inner {
        return Nil unless is-a-list($inner);
        @lists.push(all-strings($inner) // return Nil);
    }
    @lists;
}

# ---- The guarantees a contract can name.

multi guarantee('every-item-once-in-order', @in, @groups) {
    my @wanted = @in[0].list;
    my @found  = @groups.map(*.list.Slip);
    my $at     = (^max(+@wanted, +@found)).first({ (@wanted[$_] // Any) !eqv (@found[$_] // Any) });
    return Nil without $at;
    %(
        guarantee => 'every-item-once-in-order',
        position  => $at + 1,
        missing   => @wanted[$at] // Nil,
        found     => @found[$at] // Nil,
        words     => $at < @wanted
            ?? "item {$at + 1}, “{@wanted[$at]}”, is {$at < @found ?? "not where it belongs: “{@found[$at]}” is there" !! 'missing'}"
            !! phrase('checks.there-is-an-extra-item', found => @found[$at]),
    );
}

multi guarantee('full-groups-but-the-last', @in, @groups) {
    my $short = @groups.head(max(0, @groups - 1)).first({ .elems != @in[1] }, :k);
    $short //= @groups.end if @groups and @groups.tail.elems > @in[1];
    return Nil without $short;
    %(
        guarantee => 'full-groups-but-the-last',
        position  => $short + 1,
        words     => phrase('checks.group-has-items-not', group => $short + 1, held => @groups[$short].elems, size => @in[1]),
    );
}

multi guarantee($name, @, $) { stop-with('UNSUPPORTED_CONTRACT', phrase('checks.this-srcpans-does-not-know-the-guarantee', :$name)) }
