# Copyright Nige Ltd. Author: Nigel Hamilton.
# Lets a test find the checkout and the development libraries, whoever runs
# it: prove, zef or iz4.  It adds nothing where they are already installed.
use v6.d;


#| The whole suite needs iz4, a sandbox and the upstream packages.  Where zef
#| installs srcpans for somebody there are none, so t/01-installs.rakutest
#| speaks for the package and the rest stand aside.
sub skip-unless-set-up(IO::Path $kept) {
    return if $kept.d or %*ENV<SRCPANS_TEST_ALL>;
    say '1..0 # SKIP needs the development setup in ~/.local/share/srcpans-dev';
    exit 0;
}

sub EXPORT(--> Map) {
    my $kept = $*HOME.add('.local/share/srcpans-dev');
    skip-unless-set-up($kept);
    if $kept.add('raku').d {
        CompUnit::RepositoryRegistry.use-repository(CompUnit::RepositoryRegistry.repository-for-spec("inst#{$kept.add('raku')}"));
        %*ENV<RAKULIB> //= "inst#{$kept.add('raku')}";
    }
    %*ENV<PERL5LIB> //= $kept.add('perl/lib/perl5').Str if $kept.add('perl').d;
    CompUnit::RepositoryRegistry.use-repository(CompUnit::RepositoryRegistry.repository-for-spec("file#{$?FILE.IO.parent.parent.parent}"));
    Map.new: (q[$repo] => $?FILE.IO.parent.parent.parent);
}
