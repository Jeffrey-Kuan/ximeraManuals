#!/bin/bash
# tagged-pdf.sh WORK DIST FOLDER NAME
#
# Makes the tagged, accessible PDF of one chapter, FOLDER/NAME.tex, from the
# copy of the sources in WORK, and puts it in the site as
# DIST/FOLDER/NAME.pdf. LuaLaTeX compiles the chapter with tagging switched
# on and TailorSwiftBot_Dec_2026.sty loaded before the class; nothing in
# the chapter itself changes. The caller sets TEXINPUTS.
#
# A chapter that does not compile is reported as a warning on the run and
# skipped. This script always ends with status 0: a PDF that cannot be made
# never stops the website.
work=$1; dist=$2; folder=$3; name=$4
lang=${PAGE_LANGUAGE:-en}

meta="\\DocumentMetadata{lang=$lang,pdfversion=2.0,pdfstandard=UA-2,testphase=latest,tagging-setup={math/setup=mathml-SE}}"
# In print, \answer{4} typesets the answer itself. Show a blank line
# instead, tagged so that a screen reader says "blank space". Answers marked
# as given, \answer[given]{4}, are still shown.
blank='\ifdefined\defaultAnswerFormat\renewcommand\defaultAnswerFormat[1]{\MathMLintent{blank-space}{{\underline{\hspace{2em}}}}}\fi'
# In print, the correct \choice of a multipleChoice, selectAll or wordChoice
# is marked with a check mark. Leave the mark out.
nomark='\AddToHook{env/multipleChoice/begin}{\let\checkmark\relax}\AddToHook{env/selectAll/begin}{\let\checkmark\relax}\AddToHook{env/multipleChoice@/begin}{\let\checkmark\relax}'

cd "$work/$folder" || exit 0
for pass in 1 2; do
  lualatex -interaction=nonstopmode -shell-escape -jobname="$name-tagged" \
    "$meta\\RequirePackage{TailorSwiftBot_Dec_2026}\\AddToHook{class/ximera/after}{$blank$nomark}\\input{$name.tex}" \
    > "$name-tagged.txt" 2>&1 || true
done

# One report for the chapter, printed in one piece: several chapters are
# compiled at the same time.
errors=$(grep -c '^!' "$name-tagged.txt" || true)
if [ "$errors" = 0 ] && [ -s "$name-tagged.pdf" ]; then
  cp "$name-tagged.pdf" "$dist/$folder/$name.pdf"
  report="tagged PDF made: $folder/$name
$(grep -E 'Warning' "$name-tagged.txt" | sort | uniq -c | sort -rn | head -5 | cut -c1-150)"
else
  report="::warning::No tagged PDF for $folder/$name: $errors LaTeX error(s)
$(grep -A4 '^!' "$name-tagged.txt" | grep -v '^--$' | head -28 | cut -c1-150)"
fi
printf '%s\n' "$report"
exit 0
