# Two build layouts, chosen by the THESIS_PRINT environment variable:
#   latexmk main.tex                  one-sided, as submitted       -> main.pdf
#   THESIS_PRINT=1 latexmk main.tex   two-sided print for binding    -> main_print.pdf
# The print build defines \PRINTLAYOUT before main.tex is read (see the \documentclass block
# there) and uses its own job name, so its aux files and PDF never touch the one-sided ones.
$pdf_mode = 1;
if ($ENV{'THESIS_PRINT'}) {
    $jobname  = 'main_print';
    $pdflatex = 'pdflatex %O "\def\PRINTLAYOUT{}\input{%S}"';
}
