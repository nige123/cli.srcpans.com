# Copyright Nige Ltd. Author: Nigel Hamilton.
# What can be signed: one statement about one exact thing, in the in-toto
# form that other tools read.  The bytes that were signed are kept as they
# are, and its digest is of those bytes and never of a new spelling of them.
use v6.d;
use Digest::SHA256::Native;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Signing::Statement;

constant STATEMENT-TYPE is export = 'https://in-toto.io/Statement/v1';
my constant OURS        = %(
    release   => 'https://srcpans.com/attestations/recipe-release/v1',
    catalogue => 'https://srcpans.com/attestations/catalogue-snapshot/v1',
);
my constant IZ4         = 'https://iz4.you/attestations/';
my constant CHECK-OUTCOMES = <passed failed skipped error>;
constant MAPPINGS       is export = <exact local_stronger local_subset partial related incompatible>;

#| Every field of each kind, and what it holds.  One ending in ? may be left out.
my constant %FIELDS = %(
    promise        => { promise => 'promise', 'supersedes_statement_sha256?' => 'digest' },
    implementation => { promise => 'promise', software => 'text', revision => 'text', target => 'text', 'release_sha256?' => 'digest', 'source?' => 'source' },
    reliance       => {
        consumer => 'text', revision => 'text', local_promise => 'promise', required_promise => 'promise', mapping => 'mapping',
        implementation_statement_sha256 => 'digest', provider_sha256 => 'digest', binding_sha256 => 'digest',
    },
    verification   => {
        claim_sha256 => 'digest', run_id => 'text', finished_at => 'time', suite_sha256 => 'digest', environment_sha256 => 'digest',
        report_sha256 => 'digest', checks => 'checks', limitations => 'texts', 'observed_binding_sha256?' => 'digest', 'observed_provider_sha256?' => 'digest',
    },
    withdrawal     => { reason_code => 'text', effective_at => 'time', 'replacement_statement_sha256?' => 'digest' },
    catalogue      => { index_schema => 'text', revision => 'text', number => 'count', made_at => 'time', good_until => 'time' },
    release        => {
        recipe => 'text', version => 'text', target => 'text', provider_sha256 => 'digest', promises => 'promises', lineage_sha256 => 'digest', rights_sha256 => 'digest',
    },
);

constant PROMISE-FIELDS is export = <authority invariant_id revision document_sha256 foundation profile>;
my constant %SOURCE-FIELDS = %(
    repository => 'text', commit => 'text', path => 'text', file_sha256 => 'digest', 'symbol?' => 'text', 'start_line?' => 'count', 'end_line?' => 'count',
);

sub address-of(Str $kind --> Str) is export { OURS{$kind} // IZ4 ~ "$kind/v1" }

sub kind-at(Str $address) is export { %FIELDS.keys.first({ address-of($_) eq $address }) }

sub digest-of-bytes(Blob $bytes --> Str) is export { sha256-hex($bytes) }

#| The exact bytes to sign.
sub statement-bytes(Str $kind, Str $name, Str $digest, %predicate --> Blob) is export {
    my %statement = _type => STATEMENT-TYPE, subject => [%( :$name, digest => %( sha256 => $digest ) ),], predicateType => address-of($kind), :%predicate;
    my $bytes = pretty-json(%statement).encode;
    read-statement($bytes);                     # never sign what we would refuse to read
    $bytes;
}

#| A statement by its bytes: { kind, subject, name, predicate, sha256 }.
sub read-statement(Blob $bytes --> Hash) is export {
    my $text = try $bytes.decode('utf-8');
    bad('signing.not-utf-8') without $text;
    my $said = read-json($text, what => phrase('signing.a-statement'));
    bad('signing.not-a-statement') unless $said ~~ Associative and ($said<_type> // '') eq STATEMENT-TYPE;
    bad('signing.other-fields', which => 'statement') unless $said.keys.sort eqv <_type predicate predicateType subject>.sort;

    my $kind = kind-at(~$said<predicateType>) // stop-with('UNSUPPORTED_CONTRACT', phrase('signing.unknown-kind', kind => $said<predicateType>));
    my %subject = the-one-subject($said<subject>);
    check-fields($said<predicate>, %FIELDS{$kind}, $kind);
    %( :$kind, subject => %subject<digest><sha256>, name => %subject<name>, predicate => $said<predicate>, sha256 => digest-of-bytes($bytes) );
}

sub the-one-subject($subject --> Hash) {
    bad('signing.one-subject') unless $subject ~~ Positional and $subject.elems == 1 and $subject[0] ~~ Associative;
    my %one = $subject[0];
    bad('signing.one-subject') unless %one.keys.sort eqv <digest name>.sort and %one<digest> ~~ Associative and %one<digest>.keys eqv ('sha256',).Seq;
    bad('signing.one-subject') unless fits('digest', %one<digest><sha256>) and fits('text', %one<name>);
    %one;
}

sub check-fields($value, %fields, Str $what) {
    bad('signing.a-field', field => $what, :$what) unless $value ~~ Associative;
    my %known = %fields.map({ .key.subst('?', '') => .value });
    my $extra = $value.keys.sort.first({ not %known{$_} });
    bad('signing.other-fields', which => "$what ($extra)") with $extra;
    for %fields.sort(*.key) -> (:key($name), :value($type)) {
        my $field = $name.subst('?', '');
        next if $name.ends-with('?') and $value{$field}:!exists;
        bad('signing.a-field', :$field, :$what) unless fits($type, $value{$field});
    }
}

multi fits('text', $v)     { $v ~~ Str:D and so $v.trim and $v.chars <= 2000 }
multi fits('texts', $v)    { $v ~~ Positional and not $v.first({ not fits('text', $_) }).defined }
multi fits('digest', $v)   { $v ~~ Str:D and so $v ~~ / ^ <[0..9 a..f]> ** 64 $ / }
multi fits('time', $v)     { $v ~~ Str:D and so $v ~~ / ^ \d ** 4 '-' \d\d '-' \d\d 'T' \d\d ':' \d\d ':' \d\d 'Z' $ / and (try DateTime.new($v)).defined }
multi fits('count', $v)    { $v ~~ Int:D and $v !~~ Bool and $v > 0 }
multi fits('mapping', $v)  { $v ~~ Str:D and $v eq any(MAPPINGS) }
multi fits('promises', $v) { $v ~~ Positional and $v.elems > 0 and not $v.first({ not fits('promise', $_) }).defined }
multi fits('source', $v)   { check-fields($v, %SOURCE-FIELDS, 'source'); True }

multi fits('promise', $v) {
    return False unless $v ~~ Associative and $v.keys.sort eqv PROMISE-FIELDS.sort;
    return False if PROMISE-FIELDS.first({ not fits('text', $v{$_}) });
    fits('digest', $v<document_sha256>);
}

#| The same check may not be told twice: one of the two would be believed.
multi fits('checks', $v) {
    return False unless $v ~~ Positional;
    return False if $v.first({ not is-a-check($_) }).defined;
    $v.map(*<id>).unique.elems == $v.elems;
}

sub is-a-check($c --> Bool) {
    return False unless $c ~~ Associative and $c.keys.sort eqv <id outcome>.sort;
    fits('text', $c<id>) and so $c<outcome> eq any(CHECK-OUTCOMES);
}

sub bad(Str $key, *%with) { stop-with('INVALID_DOCUMENT', phrase($key, |%with)) }
