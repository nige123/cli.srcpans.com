# Copyright Nige Ltd. Author: Nigel Hamilton.
# Programming tasks, from the public list on Rosetta Code.  Only a task's
# name and address are taken: its text and code are under a licence of their
# own and are never copied.  Its robots.txt asks programs to stay out of its
# API and its search, so this reads the list a person would read.
use v6.d;
use SRCPANS::Discovery::Fetch;

unit class SRCPANS::Discovery::Source::RosettaCode;

my constant LIST       = 'https://rosettacode.org/wiki/Category:Programming_Tasks';
my constant MOST-PAGES = 12;

has SRCPANS::Discovery::Fetch $.fetch is required;
has %!tasks;                            # title => address
has $!retrieved-at;

method tasks(--> Hash) {
    return %!tasks if %!tasks;
    my $page = LIST;
    for ^MOST-PAGES {
        my %document = $!fetch.document('rosetta', $page);
        my $text     = %document<file>.IO.slurp;
        $!retrieved-at //= %document<retrieved_at>;
        %!tasks{.<title>} = .<address> for tasks-on($text);
        $page = page-after($text) // last;
    }
    %!tasks;
}

#| A task somebody chose, as a reference to follow, if it is really there.
method task-called(Str $title) {
    my $address = self.tasks{$title} // return Nil;
    %( :$title, url => $address, retrieved_at => $!retrieved-at );
}

sub tasks-on(Str $text --> List) is export {
    my $members = $text.split('id="mw-pages"', 2)[1] // return ();
    $members.split('</ul></div></div>', 2)[0].match(/ '<li><a href="' ('/wiki/' <-["]>+) '" title="' (<-["]>+) '"' /, :g)
        .map({ %( title => plainly(~.[1]), address => "https://rosettacode.org{.[0]}" ) }).List;
}

sub page-after(Str $text) {
    my $link = $text.match(/ 'pagefrom=' (<-["#&]>+) <-["]>* '"' <-[>]>* '>next page' /) // return Nil;
    "{LIST}?pagefrom=$link[0]";
}

sub plainly(Str $text --> Str) { $text.subst('&#039;', "'", :g).subst('&quot;', '"', :g).subst('&amp;', '&', :g) }
