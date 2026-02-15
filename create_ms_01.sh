#!/bin/bash
# Create and compile the manuscript

# Create main LaTeX file
cat > ms_02.tex << 'EOF'
[Paste the entire LaTeX code from my previous message here]
EOF

# Create minimal bibliography
cat > references.bib << 'EOF'
@article{reference1,
  title={Sample reference},
  author={Author, A.},
  journal={Journal},
  year={2023}
}
EOF

# Create dummy figures (requires imagemagick)
sudo apt install -y imagemagick 2>/dev/null
for fig in fig1a fig1b fig1c fig1d fig1e; do
    convert -size 100x100 xc:black ${fig}.png 2>/dev/null || touch ${fig}.png
done

# Compile
pdflatex manuscript.tex
bibtex manuscript
pdflatex manuscript.tex
pdflatex manuscript.tex

echo "Compilation complete. Open manuscript.pdf to view."
