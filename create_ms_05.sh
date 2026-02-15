#!/bin/bash
echo "=== Hebrew LaTeX Compilation ==="
echo "Choose compilation method:"
echo "1. pdfLaTeX (standard, may need Hebrew packages)"
echo "2. XeLaTeX (better Unicode support)"
echo "3. Test both"
read -p "Enter choice (1-3): " choice

TEX_FILE="ms_05.tex"
BIB_FILE="ref.bib"

case $choice in
    1)
        echo "Compiling with pdfLaTeX..."
        # Install Hebrew packages if needed
        sudo apt install -y texlive-lang-hebrew 2>/dev/null
        
        echo "First pass..."
        pdflatex -interaction=nonstopmode "$TEX_FILE"
        
        if [ -f "${TEX_FILE%.tex}.aux" ] && [ -f "$BIB_FILE" ]; then
            echo "Running bibtex..."
            bibtex "${TEX_FILE%.tex}"
            echo "Second pass..."
            pdflatex -interaction=nonstopmode "$TEX_FILE"
        fi
        
        echo "Final pass..."
        pdflatex -interaction=nonstopmode "$TEX_FILE"
        ;;
    2)
        echo "Compiling with XeLaTeX..."
        # Check if xelatex is installed
        if ! command -v xelatex &> /dev/null; then
            echo "Installing xelatex..."
            sudo apt install -y texlive-xetex
        fi
        
        echo "First pass..."
        xelatex -interaction=nonstopmode "$TEX_FILE"
        
        if [ -f "${TEX_FILE%.tex}.aux" ] && [ -f "$BIB_FILE" ]; then
            echo "Running bibtex..."
            bibtex "${TEX_FILE%.tex}"
            echo "Second pass..."
            xelatex -interaction=nonstopmode "$TEX_FILE"
        fi
        
        echo "Final pass..."
        xelatex -interaction=nonstopmode "$TEX_FILE"
        ;;
    3)
        echo "Testing both methods..."
        
        # Test 1: Simple Hebrew test with pdfLaTeX
        echo ""
        echo "=== Test 1: Simple pdfLaTeX ==="
        cat > test_pdf.tex << 'EOF'
\documentclass{article}
\usepackage[utf8]{inputenc}
\begin{document}
Test Hebrew: חכ"א vs חכמים אומרים
\end{document}
EOF
        pdflatex -interaction=nonstopmode test_pdf.tex && echo "pdfLaTeX test: SUCCESS" || echo "pdfLaTeX test: FAILED"
        
        # Test 2: XeLaTeX test
        echo ""
        echo "=== Test 2: XeLaTeX ==="
        cat > test_xe.tex << 'EOF'
\documentclass{article}
\usepackage{fontspec}
\begin{document}
Test Hebrew: חכ"א vs חכמים אומרים
\end{document}
EOF
        xelatex -interaction=nonstopmode test_xe.tex 2>/dev/null && echo "XeLaTeX test: SUCCESS" || echo "XeLaTeX test: FAILED"
        
        # Cleanup
        rm -f test_*.tex test_*.log test_*.aux test_*.pdf
        ;;
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac

if [ -f "${TEX_FILE%.tex}.pdf" ]; then
    echo "✅ PDF created: ${TEX_FILE%.tex}.pdf"
    echo "To view: xdg-open ${TEX_FILE%.tex}.pdf"
else
    echo "❌ PDF not created. Check ${TEX_FILE%.tex}.log for errors"
fi
