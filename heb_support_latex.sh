#!/bin/bash
echo "Installing Hebrew font support for LaTeX..."

# Install Hebrew fonts
sudo apt update
sudo apt install -y \
    fonts-noto \
    fonts-noto-hebrew \
    culmus \
    texlive-lang-hebrew \
    texlive-fonts-recommended

echo ""
echo "Hebrew font packages installed."
echo ""

# List available Hebrew fonts
echo "Available Hebrew fonts:"
fc-list :family | grep -i hebrew | sort

echo ""
echo "If you don't see Hebrew fonts above, try:"
echo "1. Install additional fonts: sudo apt install fonts-sil-ezra fonts-lohit-hebrew"
echo "2. Or download from: https://fonts.google.com/noto/specimen/Noto+Sans+Hebrew"
echo ""
echo "To use Hebrew in LaTeX, you have several options:"
echo "1. Use polyglossia + fontspec (as in the template)"
echo "2. Use babel + culmus: \\usepackage[english,hebrew]{babel}\\usepackage{culmus}"
echo "3. Use simple: \\usepackage[utf8]{inputenc} and type Hebrew directly"
