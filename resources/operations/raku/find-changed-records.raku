# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: difference-of-lists, compare-json
sub run(@before, @after, $key) {
    my %old = @before.map({ .{$key} => $_ });
    my %new = @after.map({ .{$key} => $_ });
    my ($removed, $added) = operation('difference-of-lists')(%old.keys.sort.Array, %new.keys.sort.Array);
    my @changed = %new.keys.sort.grep({ %old{$_} and operation('compare-json')(%old{$_}, %new{$_}) });
    %( :$added, :$removed, :@changed );
}
