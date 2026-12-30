# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($value) { return { leaves($value, '') } };

sub leaves ($value, $path) {
    my $kind = ref $value;
    return map { leaves($value->{$_}, "$path.$_") } keys %$value   if $kind eq 'HASH';
    return map { leaves($value->[$_], "$path.$_") } 0 .. $#$value  if $kind eq 'ARRAY';
    return (substr($path, 1) => $value);
}
