# Copyright Nige Ltd. Author: Nigel Hamilton.
# Two ingredients in one pan.  Each may keep its own promise while together
# they break yours, so what is judged is the whole mix on real examples.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Mix;

#| Each step is { id, takes, gives, run, fields }: the shape it takes and
#| gives, and for a step that works field by field, how each is treated.
has @.steps is required;

submethod TWEAK() {
    for @!steps.rotor(2 => -1) -> ($before, $after) {
        next if $before<gives> eq $after<takes>;
        stop-with(
            'INVALID_COMPOSITION',
            phrase('checks.nothing-joins-these-steps', id => $before<id>, gives => $before<gives>, next => $after<id>, takes => $after<takes>),
        );
    }
}

method run($input) {
    my $value = $input;
    $value = .<run>($value, .<fields> // {}) for @!steps;
    $value;
}

#| Try the mix on examples whose answers are known.  The first difference
#| names the field and offers the smallest repair.
method check(@examples --> Hash) {
    for @examples -> %example {
        my @got = self.run(%example<input>).list;
        next if canonical(@got) eq canonical(%example<expected>);
        return %( ok => False, example => %example, :@got, |first-difference(%example<expected>, @got) );
    }
    %( ok => True, tried => +@examples );
}

sub first-difference(@expected, @got --> Hash) {
    for @expected.kv -> $row, @fields {
        my $field = (^@fields).first({ canonical(@fields[$_]) ne canonical(@got[$row][$_]) });
        return difference-at($row, $field, @fields[$field], @got[$row][$field]) with $field;
    }
    %( words => phrase('checks.the-mix-gave-a-different') );
}

sub difference-at(Int $row, Int $field, $wanted, $found --> Hash) {
    %(
        row    => $row + 1,
        field  => $field + 1,
        wanted => $wanted,
        found  => $found,
        words  => phrase('checks.row-field-became', row => $row + 1, field => $field + 1, :$wanted, found => ($found // 'nothing')),
        repair => { step => 'fields', field => $field, treat => 'text' },
    );
}

#| The same mix with one field left as text by the step that changed it.
method with-field-as-text(Str $step, Int $field --> SRCPANS::Mix) {
    self.new(steps => @!steps.map({ .<id> eq $step ?? %( |$_, fields => %( |(.<fields> // {}), $field => 'text' ) ) !! $_ }));
}
