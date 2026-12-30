# Copyright Nige Ltd. Author: Nigel Hamilton.
# Lets a test find the checkout and the development libraries, whoever runs
# it: prove, zef or iz4.  It adds nothing where they are already installed.
use v6.d;


sub EXPORT(--> Map) {
    my $kept = $*HOME.add('.local/share/srcpans-dev');
    if $kept.add('raku').d {
        CompUnit::RepositoryRegistry.use-repository(CompUnit::RepositoryRegistry.repository-for-spec("inst#{$kept.add('raku')}"));
        %*ENV<RAKULIB> //= "inst#{$kept.add('raku')}";
    }
    %*ENV<PERL5LIB> //= $kept.add('perl/lib/perl5').Str if $kept.add('perl').d;
    CompUnit::RepositoryRegistry.use-repository(CompUnit::RepositoryRegistry.repository-for-spec("file#{$?FILE.IO.parent.parent.parent}"));
    Map.new: (q[$repo] => $?FILE.IO.parent.parent.parent);
}
