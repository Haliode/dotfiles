(define-module (personal fonts)
#:use-module   (guix packages)
#:use-module   (guix download)
#:use-module   (guix build-system font)
#:use-module   (gnu packages compression)
#:use-module   ((guix licenses) #:prefix license:))


(define-public font-symbols-nerd
  (package
    (name "font-symbols-nerd")
    (version "3.4.0")
    (source (origin
              (method url-fetch)
              (uri (string-append
                    "https://github.com/ryanoasis/nerd-fonts/releases/download/v"
                    version "/NerdFontsSymbolsOnly.zip"))
              (sha256 (base32 "0iscas5bvb8bgk5pcls95nfwjl7yi23q05mili43dzl0p427jqcf"))))
    (build-system font-build-system)
    (native-inputs (list unzip))
    (home-page "https://www.nerdfonts.com/")
    (synopsis "Nerd Font icons only")
    (description "The Nerd Fonts icon set as a standalone symbols font.")
    (license license:expat)))

(define-public font-geist
	       (package
		 (name "font-geist")
		 (version "1.9.2")
		 (source (origin
			   (method url-fetch)
				   (uri (string-append
					"https://github.com/vercel/geist-font/releases/download/v"
					version "/geist-font-v" version ".zip"))
			   (sha256 (base32 "1n6kjly5jkml8hd8bf6gckj43bzx14q92jaa048gp6fbipandw0m"))))
		 (build-system font-build-system)
		 (native-inputs (list unzip))
		 (home-page "https://vercel.com/font")
		 (synopsis "Geist and Geist Mono typefaces")
		 (description "Geist and Geist Mono, Vercel's sans-serif and monospace typefaces.")
		 (license license:silofl1.1)))
