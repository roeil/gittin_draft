# Makefile for LaTeX compilation with LuaLaTeX

# Variables
TEX_FILE = ms_06.tex
PDF_FILE = draft_03.pdf
BIB_FILE = ref.bib  
LATEX = lualatex 

BIBTEX = bibtex
RM = rm -f
VIEWER = open

# Default target
all: $(PDF_FILE)

$(PDF_FILE): $(TEX_FILE) $(BIB_FILE)
	$(LATEX) $(TEX_FILE)
	$(BIBTEX) $(basename $(TEX_FILE))
	$(LATEX) $(TEX_FILE)
	$(LATEX) $(TEX_FILE)
	@echo "Compilation complete."

# Quick compile (no bibliography)
quick: $(TEX_FILE)
	$(LATEX) $(TEX_FILE)
	@echo "Quick compilation complete."

# View the PDF
view: $(PDF_FILE)
	$(VIEWER) $(PDF_FILE) &

# Clean auxiliary files
clean:
	$(RM) *.aux *.log *.out *.toc *.bbl *.blg *.lof *.lot *.synctex.gz
	@echo "Auxiliary files removed."

# Deep clean (removes PDF too)
distclean: clean
	$(RM) $(PDF_FILE)
	@echo "PDF and auxiliary files removed."

# Help
help:
	@echo "Available targets:"
	@echo "  all       : Compile the PDF (default)"
	@echo "  quick     : Compile without bibliography"
	@echo "  view      : Open the PDF in viewer"
	@echo "  clean     : Remove auxiliary files"
	@echo "  distclean : Remove PDF and auxiliary files"
	@echo "  help      : Show this help"

.PHONY: all quick view clean distclean help
