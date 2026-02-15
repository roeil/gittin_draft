#!/bin/bash
# XeLaTeX Compilation Script with Hebrew Support

echo "================================================"
echo "    XeLaTeX Compiler with Hebrew Support"
echo "================================================"

# Default values
TEX_FILE="${1:-ms_06.tex}"
BIB_FILE="${2:-ref.bib}"
OUTPUT_PDF="${TEX_FILE%.tex}.pdf"
CLEANUP=false
VERBOSE=false

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -t|--tex)
            TEX_FILE="$2"
            shift 2
            ;;
        -b|--bib)
            BIB_FILE="$2"
            shift 2
            ;;
        -c|--clean)
            CLEANUP=true
            shift
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        *)
            shift
            ;;
    esac
done

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Check if files exist
check_files() {
    if [ ! -f "$TEX_FILE" ]; then
        print_error "TeX file not found: $TEX_FILE"
        exit 1
    fi
    
    if [ ! -f "$BIB_FILE" ] && grep -q "\\bibliography{" "$TEX_FILE"; then
        print_info "Creating default bibliography file..."
        cat > "$BIB_FILE" << 'EOF'
@book{zumthor1972,
  title={Essai de poétique médiévale},
  author={Zumthor, Paul},
  year={1972}
}
@book{roelli2020,
  title={Handbook of Stemmatology: History, Methodology, Digital Approaches},
  author={Roelli, Philipp},
  year={2020}
}
@article{camps2025,
  title={On the Transmission of Texts: Written Cultures as Complex Systems},
  author={Camps, Jean-Baptiste and Randon-Furling, Julien and Godreau, Ugo},
  year={2025}
}
@book{sokoloff1990,
  title={A Dictionary of Jewish Palestinian Aramaic of the Byzantine Period},
  author={Sokoloff, Michael},
  year={1990}
}
@book{haran1993,
  title={The Biblical Collection: Its Consolidation to the End of the Second Temple Times},
  author={Haran, Menahem},
  year={1993}
}
EOF
    fi
}

# Clean auxiliary files
clean_files() {
    print_info "Cleaning auxiliary files..."
    rm -f *.aux *.log *.out *.bbl *.blg *.toc *.lof *.lot \
          *.lol *.bcf *.run.xml *.synctex.gz *.fls *.fdb_latexmk \
          *.nav *.snm *.vrb 2>/dev/null
}

# Create placeholder figures
create_figures() {
    print_info "Creating placeholder figures..."
    for fig in fig1a fig1b fig1c fig1d fig1e; do
        if [ ! -f "$fig.png" ]; then
            if command -v convert &> /dev/null; then
                convert -size 400x300 xc:#f0f0f0 -pointsize 20 -fill "#666666" \
                        -gravity center -draw "text 0,0 '$fig'" "$fig.png" 2>/dev/null
                print_info "  Created: $fig.png"
            else
                touch "$fig.png"
                print_info "  Created empty: $fig.png"
            fi
        fi
    done
}

# Compile with XeLaTeX
compile() {
    local base_name="${TEX_FILE%.tex}"
    
    print_info "Compiling $TEX_FILE with XeLaTeX..."
    
    # Pass 1
    print_info "First pass..."
    if [ "$VERBOSE" = true ]; then
        xelatex -interaction=nonstopmode "$TEX_FILE"
    else
        xelatex -interaction=nonstopmode "$TEX_FILE" > /dev/null 2>&1
    fi
    
    # Check if compilation succeeded
    if [ ! -f "$base_name.aux" ]; then
        print_error "First pass failed - no .aux file generated"
        return 1
    fi
    
    # Run bibtex if needed
    if grep -q "\\bibliography{" "$TEX_FILE" && [ -f "$BIB_FILE" ]; then
        print_info "Running BibTeX..."
        if [ "$VERBOSE" = true ]; then
            bibtex "$base_name"
        else
            bibtex "$base_name" > /dev/null 2>&1
        fi
        
        # Pass 2
        print_info "Second pass (with bibliography)..."
        if [ "$VERBOSE" = true ]; then
            xelatex -interaction=nonstopmode "$TEX_FILE"
        else
            xelatex -interaction=nonstopmode "$TEX_FILE" > /dev/null 2>&1
        fi
    fi
    
    # Final pass
    print_info "Final pass..."
    if [ "$VERBOSE" = true ]; then
        xelatex -interaction=nonstopmode "$TEX_FILE"
    else
        xelatex -interaction=nonstopmode "$TEX_FILE" > /dev/null 2>&1
    fi
    
    return 0
}

# Main execution
main() {
    print_info "TeX file: $TEX_FILE"
    print_info "Bib file: $BIB_FILE"
    print_info "Output: $OUTPUT_PDF"
    echo ""
    
    check_files
    create_figures
    
    if [ "$CLEANUP" = true ]; then
        clean_files
    fi
    
    compile
    
    if [ $? -eq 0 ] && [ -f "$OUTPUT_PDF" ]; then
        print_success "Compilation successful!"
        print_info "PDF created: $OUTPUT_PDF ($(du -h "$OUTPUT_PDF" | cut -f1))"
        print_info "To view: xdg-open $OUTPUT_PDF"
    else
        print_error "Compilation failed"
        if [ -f "${TEX_FILE%.tex}.log" ]; then
            print_info "Check ${TEX_FILE%.tex}.log for errors"
            grep -i "error\|undefined\|emergency" "${TEX_FILE%.tex}.log" | head -10
        fi
    fi
    
    if [ "$CLEANUP" = true ]; then
        clean_files
    fi
}

main
