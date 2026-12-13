# Page structure for screen readers.  Run on the built pages:
#     perl -0777 -pi .github/page-structure.pl <page.html> ...
# The Ximera packages write headings at levels that do not fit together
# (WCAG 1.3.1, 2.4.6).  For each page of the site this script
#   * gives the <html> element the language of the site (LANGUAGE below),
#     if it has none (WCAG 3.1.1);
#   * makes the part names in the table of contents beside a chapter plain
#     labels of their lists; they were five <h4> ahead of the chapter itself;
#   * on the course page makes a part name <h2> (it was <h1>), a chapter name
#     on a card <h3> (it was <h2>) and the chapter's abstract a paragraph (it
#     was <h3>);
#   * turns the title, which Ximera writes hidden, into the page's <h1>, and
#     puts it above the abstract;
#   * moves the other headings up so that the highest of them is <h2>:
#     tex4ht writes \section as <h3>, which left level 2 unused.  The
#     headings of theorems, problems, hints and the like (latex/xm-a11y.4ht)
#     are written to fit under an <h3> section and move up with it.
# .github/page-structure.css keeps the look of all of this.
# A page without Ximera's hidden title is left alone, apart from the language.
#
# This belongs in the Ximera packages (@ximera/core and tex4npm).  Remove the
# script, its style sheet and the workflow step once the packages do it.
BEGIN { $LANGUAGE = $ENV{PAGE_LANGUAGE} || 'en'; }

s/<html(?![^>]*\slang=)/<html lang="$LANGUAGE"/;

if (/<div class="ximera-title" style="display:none">/) {

  # ---- table of contents beside a chapter ---------------------------------
  my $toc = 0;
  s{<h4 class="xourse-toc-part">(.*?)</h4>(\s*)<ol class="xourse-toc-list"}
   {$toc++; qq{<p class="xourse-toc-part" id="xourse-toc-part-$toc">$1</p>$2<ol class="xourse-toc-list" aria-labelledby="xourse-toc-part-$toc"}}gse;

  # ---- course page: parts and cards ---------------------------------------
  my $parts = s{<h1(\s[^>]*class="card part"[^>]*)>(.*?)</h1>}{<h2$1>$2</h2>}gs;
  my $card  = $parts ? 3 : 2;
  s{(<a class="activity card[^"]*"[^>]*>)\s*<h2>((?:(?!</a>).)*?)</h2>(?:\s*<h3>((?:(?!</a>).)*?)</h3>)?}
   {$1 . qq{<h$card class="activity-title">$2</h$card>}
       . (defined $3 && length $3 ? qq{<p class="activity-abstract">$3</p>} : '')}gse;

  # ---- the title as h1 -----------------------------------------------------
  if (!/<h1[\s>]/) {
    my $hidden = qr{<div class="maketitle">\s*<div class="ximera-title" style="display:none">\s*(.*?)\s*</div>\s*</div>}s;
    my $nodiv  = qr{(?:(?!<div).)*?}s;
    my $upto   = qr{(?:(?!<div class="(?:abstract|maketitle)").)*?}s;
    # title above the (empty) preamble block and the abstract ...
    s{(<div class="preamble">$upto<div class="abstract">$nodiv</div>\s*)$hidden}
     {<div class="maketitle"><h1 class="titleHead ximera-title">$2</h1></div>\n$1}s
    # ... or, on a page built differently, where it stands
    or s{$hidden}{<div class="maketitle"><h1 class="titleHead ximera-title">$1</h1></div>}s;
  }

  if (/<h1[\s>]/) {
    # ---- the highest heading below the title is h2 -------------------------
    my $top = 7;
    while (/<h([2-6])(?=[\s>])/g) { $top = $1 if $1 < $top; }
    if ($top > 2 && $top < 7) {
      my $up = $top - 2;
      s{<(/?)h([3-6])(?=[\s>])}{"<$1h" . ($2 - $up)}ge;
    }
  }
}
