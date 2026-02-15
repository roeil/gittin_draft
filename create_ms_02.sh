#!/bin/bash
# Simple compilation script for existing ms_02.tex

echo "=== Compiling manuscript ==="

# Check if ms_02.tex exists
if [ ! -f "ms_02.tex" ]; then
    echo "ERROR: ms_02.tex not found!"
    echo "Please create ms_02.tex first with your LaTeX content"
    exit 1
fi

echo "1. Found ms_02.tex"

# Create references if not exists
if [ ! -f "references.bib" ]; then
    echo "2. Creating references.bib..."
    cat > references.bib << 'EOF'
@article{reference1,
  title={Sample reference for Talmud studies},
  author={Researcher, A.},
  journal={Journal of Manuscript Studies},
  volume={42},
  pages={1--20},
  year={2023}
}
@book{talmud2020,
  title={Talmudic Manuscript Studies},
  author={Scholar, B.},
  year={2020},
  publisher={Academic Press}
}
EOF
else
    echo "2. Using existing references.bib"
fi

# Create dummy figures if needed
echo "3. Checking figures..."
for fig in fig1a fig1b fig1c fig1d fig1e; do
    if [ ! -f "${fig}.png" ]; then
        echo "   Creating placeholder: ${fig}.png"
        # Create simple placeholder using convert or touch
        if command -v convert &> /dev/null; then
            convert -size 300x200 xc:#cccccc -pointsize 20 -fill black -gravity center -draw "text 0,0 '${fig}'" ${fig}.png 2>/dev/null || touch ${fig}.png
        else
            touch ${fig}.png
        fi
    fi
done

# Compile
echo "4. Compiling with pdflatex..."
echo "   First pass..."
pdflatex -interaction=nonstopmode ms_02.tex

if [ -f "ms_02.aux" ]; then
    echo "   Running bibtex..."
    bibtex ms_02
    
    echo "   Second pass..."
    pdflatex -interaction=nonstopmode ms_02.tex
    
    echo "   Final pass..."
    pdflatex -interaction=nonstopmode ms_02.tex
else
    echo "   WARNING: No .aux file generated. Running pdflatex again..."
    pdflatex -interaction=nonstopmode ms_02.tex
    pdflatex -interaction=nonstopmode ms_02.tex
fi

# Check if PDF was created
if [ -f "ms_02.pdf" ]; then
    echo "=== SUCCESS: ms_02.pdf created ==="
    echo "File size: $(du -h ms_02.pdf | cut -f1)"
else
    echo "=== WARNING: PDF might not have been created ==="
fi
