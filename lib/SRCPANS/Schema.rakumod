# Copyright Nige Ltd. Author: Nigel Hamilton.
# Checks a document against its schema in contracts/v1.  It reads the part
# of JSON Schema those files use: type, const, enum, pattern, required,
# properties, additionalProperties, items, minimum, minLength.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Schema;

#| Every way the value breaks its schema, each with where it is.
sub faults-in($value, %schema, Str $at = '$' --> List) is export {
    with %schema<type> -> $type {
        return ("$at should be {$type.join(' or ')}",) unless $type.list.first({ is-a($_, $value) });
    }
    return ("$at should be {%schema<const>}",) if %schema<const>:exists and not $value eqv %schema<const>;
    return (
        phrase('checks.is-not-one-of', :$at, allowed => %schema<enum>.join(', ')),
    ) if %schema<enum> and $value.Str eq none(%schema<enum>.map(*.Str));

    given $value {
        when Associative { faults-in-object($value, %schema, $at) }
        when Positional  { faults-in-list($value, %schema, $at)   }
        when Str         { faults-in-text($value, %schema, $at)   }
        when Numeric     { faults-in-number($value, %schema, $at) }
        default          { () }
    }
}

sub check-against(%schema, $value, Str :$what!) is export {
    my @faults = faults-in($value, %schema);
    stop-with('INVALID_DOCUMENT', phrase('checks.does-not-fit-its-schema', :$what, fault => @faults[0]), faults => @faults.head(5).Array) if @faults;
    $value;
}

multi is-a('object', $v)  { $v ~~ Associative }
multi is-a('array', $v)   { $v ~~ Positional }
multi is-a('string', $v)  { $v ~~ Str:D }
multi is-a('integer', $v) { $v ~~ Int:D and $v !~~ Bool }
multi is-a('number', $v)  { $v ~~ Numeric:D and $v !~~ Bool }
multi is-a('boolean', $v) { $v ~~ Bool:D }
multi is-a('null', $v)    { not $v.defined }

sub faults-in-object(%value, %schema, $at) {
    my %known   = %schema<properties> // {};
    my @missing = (%schema<required> // []).grep({ %value{$_}:!exists }).map({ "$at has no $_" });
    my $extra   = %schema<additionalProperties> // True;
    my @surplus = $extra === False ?? %value.keys.grep({ %known{$_}:!exists }).sort.map({ phrase('checks.has-an-unknown-field', :$at, field => $_) }) !! ();
    my @inside  = %value.keys.sort.map: -> $key {
        my $rule = %known{$key} // ($extra ~~ Associative ?? $extra !! Nil);
        $rule ?? |faults-in(%value{$key}, $rule, "$at.$key") !! Empty;
    };
    (|@missing, |@surplus, |@inside);
}

sub faults-in-list(@value, %schema, $at) {
    my $rule = %schema<items>;
    return () without $rule;
    @value.pairs.map({ |faults-in(.value, $rule, "{$at}[{.key}]") }).List;
}

sub faults-in-number($value, %schema, $at) {
    my $least = %schema<minimum>;
    return () without $least;
    $value < $least ?? ("$at is below $least",) !! ();
}

sub faults-in-text(Str $value, %schema, $at) {
    return ("$at is empty",) if $value.chars < (%schema<minLength> // 0);
    with %schema<pattern> -> $pattern {
        return (phrase('checks.is-not-written-as', :$at),) unless matches($value, $pattern);
    }
    ();
}

#| The patterns the schemas use, by their exact text.  A schema is data, so
#| its pattern is looked up here and never evaluated.
my constant %PATTERNS = %(
    '^https://[^ ]+$'              => rx/ ^ 'https://' \S+ $ /,
    '^https://iz4.you/p/[A-Za-z0-9_-]+$' => rx/ ^ 'https://iz4.you/p/' <[A..Z a..z 0..9 _ -]>+ $ /,
    '^[a-z][a-z0-9-]*$'            => rx/ ^ <[a..z]> <[a..z 0..9 -]>* $ /,
    '^[0-9a-f]{64}$'               => rx/ ^ <[0..9 a..f]> ** 64 $ /,
    '^[0-9]+\.[0-9]+\.[0-9]+$'     => rx/ ^ \d+ '.' \d+ '.' \d+ $ /,
    '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' => rx/ ^ \d ** 4 '-' \d ** 2 '-' \d ** 2 $ /,
    '^[a-z0-9.-]+$'                => rx/ ^ <[a..z 0..9 . -]>+ $ /,
);

sub matches(Str $value, Str $pattern --> Bool) {
    my $rule = %PATTERNS{$pattern} // stop-with('UNSUPPORTED_CONTRACT', phrase('checks.this-srcpans-does-not-know-the-pattern', :$pattern));
    so $value ~~ $rule;
}
