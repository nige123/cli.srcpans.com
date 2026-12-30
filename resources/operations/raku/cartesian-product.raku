# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@lists) {
    my @made = [],;
    for @lists -> @next { @made = @made.map(-> @so-far { |@next.map({ [ |@so-far, $_ ] }) }) }
    @made;
}
