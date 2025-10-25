;12A114 (HII Region Spectra)
;===========================
;
; Use v7.0
;
; alias inittmbidl 'cd /export/home/duli/dbalser/software/idl/tmbidl/v7.0/startup/ ; source TMBIDL.INIT.TCSH; idl'
;
;start,2 
;
;@../../sandboxes/dsb/COMPILE.DSB
;
;TMBIDL-->attach,3,/auto
;Opening NSAVE file with automatic naming conventions
;Input NSAVE file name with no extensions: (no quotes)
;NSAVE file=/export/home/duli/dbalser/science/obs/gbt/he3/data/nsave12A114
;
;rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
;

; -------------------------------------------------------------
;                                 S206
; -------------------------------------------------------------
src = 'S206'
offset = 0.0
;
; he3
band='he3'
filename = '~dbalser/s206_he3.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5

;
; h114
band='h114'
filename = '~dbalser/s206_h114.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=4
;
; h130
band='h130'
filename = '~dbalser/s206_h130.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=4
;
; h91
band='h91'
filename = '~dbalser/s206_h91.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5
;
; h115
band='h115'
filename = '~dbalser/s206_h115.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=9
;
; h144
band='h144'
filename = '~dbalser/s206_h144.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=4
;
; h152
band='h152'
filename = '~dbalser/s206_h152.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5
;
; h131
band='h131'
filename = '~dbalser/s206_h131.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5


; -------------------------------------------------------------
;                                 S209
; -------------------------------------------------------------
src = 'S209'
offset = 1.5
;
; he3
band='he3'
filename = '~dbalser/s209_he3.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=4
;
; h114
band='h114'
filename = '~dbalser/s209_h114.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=4
;
; h130
band='h130'
filename = '~dbalser/s209_h130.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h91
band='h91'
filename = '~dbalser/s209_h91.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h115
band='h115'
filename = '~dbalser/s209_h115.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5
;
; h144
band='h144'
filename = '~dbalser/s209_h144.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h152
band='h152'
filename = '~dbalser/s209_h152.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=4
;
; h131
band='h131'
filename = '~dbalser/s209_h131.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5


; -------------------------------------------------------------
;                                 NGC7538G
; -------------------------------------------------------------
src = 'NGC7538G'
offset = 2.3

;
; he3
band='he3'
filename = '~dbalser/ngc7538_he3.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=4
;
; h114
band='h114'
filename = '~dbalser/ngc7538_h114.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5, setyval=1
;
; h130
band='h130'
filename = '~dbalser/ngc7538_h130.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h91
band='h91'
filename = '~dbalser/ngc7538_h91.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5, setyval=1
;
; h115
band='h115'
filename = '~dbalser/ngc7538_h115.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5, setyval=1
;
; h144
band='h144'
filename = '~dbalser/ngc7538_h144.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=4
;
; h152
band='h152'
filename = '~dbalser/ngc7538_h152.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5
;
; h131
band='h131'
filename = '~dbalser/ngc7538_h131.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5, setyval=1




; -------------------------------------------------------------
;                                 M16G
; -------------------------------------------------------------
src = 'M16G'
offset = -0.5

;
; he3
band='he3'
filename = '~dbalser/m16_he3.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h114
band='h114'
filename = '~dbalser/m16_h114.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=4, setyval=1
;
; h130
band='h130'
filename = '~dbalser/m16_h130.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h91
band='h91'
filename = '~dbalser/m16_h91.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3, setyval=1
;
; h115
band='h115'
filename = '~dbalser/m16_h115.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5
;
; h144
band='h144'
filename = '~dbalser/m16_h144.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h152
band='h152'
filename = '~dbalser/m16_h152.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h131
band='h131'
filename = '~dbalser/m16_h131.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5





; -------------------------------------------------------------
;                                 G29.9G
; -------------------------------------------------------------
src = 'G29.9G'
offset = -2.0

;
; he3
band='he3'
filename = '~dbalser/g29.9_he3.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=4
;
; h114
band='h114'
filename = '~dbalser/g29.9_h114.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3, setyval=1
;
; h130
band='h130'
filename = '~dbalser/g29.9_h130.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h91
band='h91'
filename = '~dbalser/g29.9_h91.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=4, setyval=1
;
; h115
band='h115'
filename = '~dbalser/g29.9_h115.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5, setyval=1
;
; h144
band='h144'
filename = '~dbalser/g29.9_h144.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h152
band='h152'
filename = '~dbalser/g29.9_h152.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=5
;
; h131
band='h131'
filename = '~dbalser/g29.9_h131.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=7, setyval=1




; -------------------------------------------------------------
;                                 G201.6
; -------------------------------------------------------------
src = 'G201.6'
offset = -0.5

;
; he3
band='he3'
filename = '~dbalser/G201.6_he3.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h114
band='h114'
filename = '~dbalser/G201.6_h114.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h130
band='h130'
filename = '~dbalser/G201.6_h130.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h91
band='h91'
filename = '~dbalser/G201.6_h91.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h115
band='h115'
filename = '~dbalser/G201.6_h115.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h144
band='h144'
filename = '~dbalser/G201.6_h144.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h152
band='h152'
filename = '~dbalser/G201.6_h152.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3
;
; h131
band='h131'
filename = '~dbalser/G201.6_h131.dat'
he3Spectra, src, band, offset=offset, filename=filename, nfit=3


