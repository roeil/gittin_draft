#!/bin/bash
# Script to ensure citations are properly processed

echo "=== Full LaTeX Compilation with Bibliography ==="

# Check files
if [ ! -f "ms_05.tex" ]; then
    echo "Error: ms_05.tex not found!"
    exit 1
fi

if [ ! -f "ref.bib" ]; then
    echo "Error: ref.bib not found!"
    echo "Creating minimal ref.bib..."
    cat > ref.bib << 'EOF'
@book{placeholder,
  title = {Placeholder},
  author = {Author},
  year = {2023}
}
EOF
fi

echo "Step 1: First pdflatex pass (generates .aux file)"
pdflatex -interaction=nonstopmode ms_05.tex

echo ""
echo "Step 2: Check if .aux file was created"
if [ -f "ms_05.aux" ]; then
    echo "✓ .aux file found, running bibtex..."
    bibtex ms_05
else
    echo "✗ No .aux file! Check for LaTeX errors above."
    echo "Trying to continue anyway..."
fi

echo ""
echo "Step 3: Second pdflatex pass (includes citations)"
pdflatex -interaction=nonstopmode ms_05.tex

echo ""
echo "Step 4: Third pdflatex pass (resolves cross-references)"
pdflatex -interaction=nonstopmode ms_05.tex

echo ""
echo "Step 5: Check results"
if [ -f "ms_05.pdf" ]; then
    echo "✅ SUCCESS: ms_05.pdf created"
    echo ""
    echo "To check if citations appear:"
    echo "1. Open ms_05.pdf"
    echo "2. Look for numbers in brackets like [1], [2], etc."
    echo "3. Check the References section at the end"
    
    # Check if bibliography was included
    if pdftotext ms_05.pdf - 2>/dev/null | grep -q "References\|Bibliography"; then
        echo "✓ References section found in PDF"
    fi
else
    echo "❌ ERROR: PDF not created"
    echo "Check ms_05.log for errors"
fi

echo ""
echo "=== Done ==="
