# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($folder, $name) {
    die 'OUTSIDE: that name leads out of the folder' if leads-out($name);
    my @place;
    for steps-in($name) { $_ eq '..' ?? @place.pop !! @place.push($_) }
    ($folder, |@place).join('/');
}

sub steps-in(Str $name --> List) { $name.split('/').grep({ $_ ne '' and $_ ne '.' }).List }

#| Whether following the name ever goes above where it began.
sub leads-out(Str $name --> Bool) {
    return True if $name.starts-with('/') or $name.contains("\0");
    my @depths = [\+] steps-in($name).map({ $_ eq '..' ?? -1 !! 1 });
    so @depths.first(* < 0);
}
