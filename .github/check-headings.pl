# Check the heading structure of built pages.  Run after page-structure.pl:
#     perl .github/check-headings.pl <page.html> ...
# For every page that has a Ximera title it reports
#   * a missing language on <html>;
#   * no <h1>, or more than one;
#   * a heading before the <h1>;
#   * a level that is skipped on the way down (h2 followed by h4);
#   * a heading without text.
# It prints one line for each fault and ends with status 1 if there was any.
use strict;
use warnings;

my $faults = 0;
my $pages  = 0;
for my $file (@ARGV) {
  open(my $in, '<:encoding(UTF-8)', $file) or die "$file: $!";
  local $/;
  my $html = <$in>;
  close $in;
  next unless $html =~ /class="[^"]*\bximera-title\b/;
  $pages++;

  my @found;
  push @found, 'no language on <html>' unless $html =~ /<html[^>]*\slang="[a-zA-Z-]+"/;

  my @levels;
  while ($html =~ m{<h([1-6])(?=[\s>])[^>]*>(.*?)</h\1>}gs) {
    my ($level, $text) = ($1, $2);
    push @levels, $level;
    $text =~ s/<[^>]*>//g;
    push @found, "h$level without text" unless $text =~ /\S/;
  }
  my $h1 = grep { $_ == 1 } @levels;
  push @found, "$h1 h1 (there must be one)" unless $h1 == 1;
  push @found, "the first heading is h$levels[0], not h1" if @levels && $levels[0] != 1;
  for my $i (1 .. $#levels) {
    push @found, "h$levels[$i-1] is followed by h$levels[$i]" if $levels[$i] > $levels[$i-1] + 1;
  }

  my %seen;
  for my $fault (grep { !$seen{$_}++ } @found) {
    print "::error file=$file\::$file: $fault\n";
    $faults++;
  }
}
print "pages checked: $pages, faults: $faults\n";
exit($faults ? 1 : 0);
