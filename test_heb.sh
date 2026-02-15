cat > simple_hebrew_test.tex << 'EOF'
\documentclass{article}
% METHOD 1: Basic UTF-8
\usepackage[utf8]{inputenc}
\usepackage[T1]{fontenc}
\begin{document}

\textbf{Test 1: Direct UTF-8 Hebrew}
חכ"א vs חכמים אומרים

\vspace{1cm}
\textbf{Test 2: In texttt}
\texttt{חכ"א vs חכמים אומרים}

\vspace{1cm}
\textbf{Test 3: As a figure label}
\begin{figure}[h]
\centering
\fbox{\parbox{0.8\textwidth}{\centering\Large חכ"א vs חכמים אומרים}}
\caption{Hebrew text in a box}
\end{figure}

\end{document}
EOF
