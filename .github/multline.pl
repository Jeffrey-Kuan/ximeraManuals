#!/usr/bin/perl -0pi
# .github/multline.pl PAGE.html ...
#
# MathJax breaks a formula that is too wide for the text column into lines
# (src/intent.cfg turns that on), but not inside a multline. In each
# multline block of a page, this makes the multline an equation: it keeps
# its one number, and its \\ still starts a new line. Only the formula
# blocks that TeX4ht writes (<div class="mathjax-env mathjax-multline">)
# are changed, not LaTeX shown as code on a page.
s#(<div class="mathjax-env mathjax-multline\*?">)(.*?)(</div>)#
  my ($open, $math, $close) = ($1, $2, $3);
  $math =~ s/\\(begin|end)\{multline(\*?)\}/\\$1\{equation$2\}/g;
  "$open$math$close"
#gse;
