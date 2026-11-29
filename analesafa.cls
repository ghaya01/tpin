%% This program is free software; you can redistribute  it and/or modify it under the  terms of the GNU General Public  License as published by the Free Software Foundation; either  version 2 of the License, or (at your option) any later version.

%% This program  is distributed in the  hope that it will  be useful, but WITHOUT   ANY  WARRANTY;   without  even   the  implied   warranty  of MERCHANTABILITY  or FITNESS  FOR A  PARTICULAR PURPOSE.   See  the GNU
%% General Public License for more details.

%% Este archivo 'analesafa.cls' es el class file para publicaciones en la revista Anales de la Asociación Física Argentina.
%% Versión actualizada el 13/02/2020 por Mónica B. Agüero

\ProcessOptions\relax
\LoadClass[twoside,a4paper,10pt,twocolumn]{article}
\usepackage[utf8]{inputenc} 
\usepackage{csquotes}
%\usepackage{xpatch}
\usepackage[english]{babel}
%-------------------------------------------------------------
% TEXTO
\usepackage[T1]{fontenc}        % Usar la codificación T1
\usepackage{mathptmx}           % Adobe Times Roman como fuente predeterminada   
\usepackage[dvipsnames]{xcolor} % texto en color
%-------------------------------------------------------------
% DIMENSIONES DE LA PÁGINA
\usepackage{geometry} 
\geometry{top=2.25cm} 
\geometry{bottom=2.25cm} 
\geometry{left=2cm} 
\geometry{right=2cm} 
%-----------------------------------------------------------
% ENCABEZADO & PIE DE PÁGINA (Edición: ANALES AFA)
\usepackage{fancyhdr} 
\pagestyle{fancy}
\renewcommand{\headrulewidth}{0pt} 
\lhead{}\chead{}\rhead{}
%-----------------------------------------------------------
% CONFIGURACIÓN DE SECCIONES Y SUBSECCIONES 
\usepackage{titlesec}
\titleformat*{\section}{\fontsize{10}{12}\rmfamily\bfseries\upshape}
\titlespacing*{\section}{0pt}{1.5ex}{0.8ex}
\titleformat*{\subsection}{\fontsize{10}{12}\rmfamily\bfseries\upshape}
\titlespacing*{\subsection}{0pt}{1.2ex}{0.6ex}
\renewcommand\thesection{\Roman{section}}   % numera las secciones con números romanos
\setcounter{secnumdepth}{1}                 % no numera las subsecciones
%--------------------------------------------------------------
% CONFIGURACIÓN PARA AUTORES Y FILIACIONES
\usepackage{varwidth}
\usepackage[affil-it]{authblk}
\newcommand{\filiacion}[2]{\affil[#1]{\protect\begin{varwidth}[t]{\linewidth}\protect\centering {\it #2} \protect\end{varwidth}}}
\newcommand{\autor}[2]{\author[#1]{\bf #2}}
\newcommand{\corresponding}[2]{\author[#1]{\bf #2\thanks{}}}
\newcommand{\email}[1]{\begin{NoHyper}                        % dirección e-mail
                      \let\thefootnote\relax\footnotetext{#1}
                      \end{NoHyper}
                      }  
\renewcommand\Affilfont{\itshape\small}
 %--------------------------------------------------------------                     
 % CONFIGURACIÓN DE TÍTULO Y RESUMEN                     
%\usepackage[titles,subfigure]{tocloft}   
\newcommand{\fecha}[1]{\date{\vspace{-2ex}\small{#1}}}
% If the first argument is empty, no line break is emitted (avoids "There's no line here to end")
\newcommand{\titulo}[2]{\title{\large{\bf{\if\relax\detokenize{#1}\relax\else #1 \\ \vspace{1.5ex}\fi #2 }}}}
\newcommand{\esresumen}[1]{\small{#1 \par}\vspace{1.2ex}}
\newcommand{\pclaves}[1]{\small{\emph{#1} \par}\vspace{1.2ex}}
\newcommand{\enresumen}[1]{\small{#1 \par}\vspace{1.5ex}}
\newcommand{\keywords}[1]{\small{\emph{#1} \par}\vspace{1.5ex}}
\newcommand{\DOI}[1]{\small{\normalfont{#1}}\vspace{0ex}}
%-------------------------------------------------------------
% CONFIGURACIÓN DE HIPERVÍNCULOS
\usepackage[colorlinks = true,
            linkcolor = black,
            urlcolor  = blue,
            citecolor = blue]{hyperref} 
%-------------------------------------------------------------
% CONFIGURACIÓN DE LOS EPÍGRAFES DE TABLAS Y FIGURAS
\usepackage[format=plain,
            font=small,
            labelfont=it,
            textfont=it,
            belowskip=-5pt,
            aboveskip=3pt]{caption}
%-----------------------------------------------------------------
% FIGURAS
\usepackage{graphicx} 
\usepackage{float} % Permite usar la opción [H] para posicionar la figura.
\usepackage{subfig} 
%-----------------------------------------------------------------
% TABLAS
\usepackage{booktabs} 
\usepackage{array} 
\makeatletter
 % línea gruesa para tabla
\newcommand{\thickhline}{              
   \noalign {\ifnum 0=`}\fi \hrule height 1.5pt
    \futurelet \reserved@a \@xhline
}
\addto\captionsenglish{\renewcommand\tablename{TABLE}}
%-------------------------------------------------------------
% ECUACIONES
\usepackage[nodisplayskipstretch]{setspace} % espaciado entre ec. y texto
\usepackage{amsmath,bm}   % \bm: ecuaciones en negrita
\usepackage{units}        % \unit[VALOR]{UNIDAD}
%-----------------------------------------------------------------
% LISTAS
\usepackage{paralist} % útil para configurar listas
\usepackage{enumitem} % permite modificar el espacio entre ítems.
%-----------------------------------------------------------------
% BIBLIOGRAFÍA
%\usepackage{natbib}
%\usepackage[numbers]{natbib} 
\usepackage[backend=biber,style=nature]{biblatex}
\DeclareNameAlias{author}{given-family}
\addbibresource{referencias.bib}
\DeclareFieldFormat{labelnumberwidth}{\mkbibbrackets{#1}}
\DeclareFieldFormat{journaltitle}{#1\isdot}

%nuevo
\ExecuteBibliographyOptions{doi=false}
\DeclareFieldFormat{doilink}{%
\iffieldundef{doi}{#1}%
{\href{http://dx.doi.org/\thefield{doi}}{#1}}}

\DeclareBibliographyDriver{article}{%
  \usebibmacro{bibindex}%
  \usebibmacro{begentry}%
  \usebibmacro{author/translator+others}%
  \setunit{\labelnamepunct}\newblock
  \usebibmacro{title}%
  \newunit
  \printlist{language}%
  \newunit\newblock
  \usebibmacro{byauthor}%
  \newunit\newblock
  \usebibmacro{bytranslator+others}%
  \newunit\newblock
  \printfield{version}%
  \newunit\newblock
  %\usebibmacro{in:}%
  \printtext[doilink]{%
  \usebibmacro{journal+issuetitle}%
  \newunit
  \usebibmacro{byeditor+others}%
  \newunit
  \usebibmacro{note+pages}%
  \setunit{\space}%
  }%
  \printtext[doilink]{%
  (\usebibmacro{date})%
  }%
  \newunit\newblock
  \iftoggle{bbx:isbn}
    {\printfield{issn}}
    {}%
  \newunit\newblock
  \usebibmacro{doi+eprint+url}%
  \newunit\newblock
  \usebibmacro{addendum+pubstate}%
  \setunit{\bibpagerefpunct}\newblock
  \usebibmacro{pageref}%
  \usebibmacro{finentry}}





%==============================================================
% Edición: ANALES AFA
\pagestyle{empty}               % eliminar nro. de página y encabezado
%\usepackage[switch]{lineno}     % para Prueba de Galera
%\include{SB_numeracion_lineas} % para Prueba de Galera  
%\include{SB_vol_nro}           % datos de la publicación