#!/bin/bash
# web-copy.sh SOURCE.tex DEST.tex
#
# Makes the copy of a tagged source that Ximera's web build (tex4npm)
# compiles. A tagged source is written for LuaLaTeX, as a tagged PDF: it
# starts with \DocumentMetadata{...} and loads TailorSwiftBot before the
# class. The web build compiles with pdfLaTeX and tex4ht, which cannot take
# those lines. This leaves out what only LuaLaTeX or the PDF needs:
#   \DocumentMetadata{...}              (tagging: PDF only)
#   \RequirePackage{TailorSwiftBot...}  (any version; the web pages get the
#                                        same commands from xmintent.sty,
#                                        which xmPreamble.tex loads)
#   \pdfvariable ...                    (LuaTeX only)
# Each must be on a line of its own, and \DocumentMetadata{...} on one line.
# Everything else is copied as it is. The source itself is not changed.
#
# The same idea as web/web-copy.sh in github.com/Jeffrey-Kuan/new-paper,
# without the parts that are only for a paper (fonts, title, author).
set -e
src="$1"; dest="$2"
perl -ne '
  next if /^\s*\\DocumentMetadata\b/;
  next if /^\s*\\RequirePackage\{TailorSwiftBot[^}]*\}/;
  next if /^\s*\\pdfvariable\b/;
  print;
' "$src" > "$dest"
