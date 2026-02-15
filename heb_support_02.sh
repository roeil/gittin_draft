#!/bin/bash
echo "=== Installing Hebrew LaTeX Support ==="

# Install necessary packages
echo "1. Installing Hebrew fonts and packages..."
sudo apt update
sudo apt install -y \
    texlive-lang-hebrew \
    texlive-fonts-recommended \
    culmus \
    fonts-sil-ezra \
    fonts-lohit-hebrew \
    fonts-noto \
    fonts-noto-hebrew

echo ""
echo "2. Testing Hebrew display..."
echo "Available Hebrew fonts:"
fc-list :family | grep -i hebrew | sort | head -20

echo ""
echo "3. Creating test files..."

# Test 1: Simple UTF-8
cat > test1.tex << 'EOF'
\documentclass{article}
\usepackage[utf8]{inputenc}
\begin{document}
Test 1 (direct UTF-8): חכ"א vs חכמים אומרים
\end{document}
EOF

# Test 2: With babel
cat > test2.tex << 'EOF'
\documentclass{article}
\usepackage[utf8]{inputenc}
\usepackage[english,hebrew]{babel}
\begin{document}
Test 2 (with babel): \begin{hebrew}חכ"א\end{hebrew} vs \begin{hebrew}חכמים אומרים\end{hebrew}
\end{document}
EOF

# Test 3: With bidi
cat > test3.tex << 'EOF'
\documentclass{article}
\usepackage[utf8]{inputenc}
\usepackage{bidi}
\begin{document}
Test 3 (with bidi): \begin{RTL}חכ"א\end{RTL} vs \begin{RTL}חכמים אומרים\end{RTL}
\end{document}
EOF

# Test 4: XeLaTeX
cat > test4.tex << 'EOF'
\documentclass{article}
\usepackage{fontspec}
\setmainfont{DejaVu Serif}
\newfontfamily\hebrewfont{DejaVu Sans}
\begin{document}
Test 4 (XeLaTeX): חכ"א vs חכמים אומרים
\end{document}
EOF

echo ""
echo "4. Compiling test files..."

# Test each method
for i in 1 2 3; do
    echo ""
    echo "=== Test $i (pdfLaTeX) ==="
    pdflatex -interaction=nonstopmode test${i}.tex 2>&1 | grep -E "(Output|Error|warning)"
    if [ -f "test${i}.pdf" ]; then
        echo "✓ PDF created: test${i}.pdf"
        # Extract text to see if Hebrew appears
        pdftotext test${i}.pdf - 2>/dev/null | grep -o "[[:print:]]*" | head -5
    else
        echo "✗ PDF not created"
    fi
done

echo ""
echo "=== Test 4 (XeLaTeX) ==="
if command -v xelatex &> /dev/null; then
    xelatex -interaction=nonstopmode test4.tex 2>&1 | grep -E "(Output|Error|warning)"
    if [ -f "test4.pdf" ]; then
        echo "✓ PDF created: test4.pdf"
    else
        echo "✗ PDF not created"
    fi
else
    echo "xelatex not installed. Install with: sudo apt install texlive-xetex"
fi

echo ""
echo "=== Summary ==="
echo "Test files created: test1.tex, test2.tex, test3.tex, test4.tex"
echo "Open any PDF to check Hebrew:"
echo "  xdg-open test1.pdf"
echo ""
echo "If Hebrew doesn't show, try:"
echo "1. Check your text editor saves as UTF-8"
echo "2. Install missing fonts: sudo apt install fonts-noto-hebrew"
echo "3. Use XeLaTeX: xelatex document.tex"
