pro gaiapm,xmax=xmax,xmin=xmin,ymax=ymax,ymin=ymin,$
            stars=stars,hist=hist,help=help,ps=ps
;+
; NAME: GAIAPM             
;       
;        ============================================================
;        Syntax:gaiapm,xmax=xmax,xmin=xmin,ymax=ymax,ymin=ymin,$
;                        hist=hist,help=help,ps=ps
;        ============================================================
;
;   gaiapm  - Get GAIA propermotions for stars in Cyg OB2
;   -------
;
;
;   KEYWORDS:  xmin - minimum longitude
;              xmax - maximum longitude
;              ymin - maximum latitude
;              ymax - maximum latitude
;             stars - plot the OB stars in and around Cyg OB2
;                       (Wright et al. 2015, Berlanas et al. 2017)  
;              hist - draw a histogram of the parallaxes (binsize = 0.05)  
;              help - gives this help
;                ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 2 May 2018 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'gaiapm' & return & endif 
;
if Keyword_Set(ps) then printon
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
oldplthdr=!plthdr
hdroff

;
if ~keyword_set(xmax) then xmax = 82
if ~keyword_set(xmin) then xmin = 78
if ~keyword_set(ymax) then ymax = 3
if ~keyword_set(ymin) then ymin = -1
;
;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;; READ IN ALL OF THE GAIA DATA FOR CYG OB2 ;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

datadir='/home/danryb/Cygnus/data/GAIA/'
files = file_search('/home/danryb/Cygnus/data/GAIA/GaiaSource*')

;
idg                    = []
rag                    = []
rag_error              = []
decg                   = []
decg_error             = []
parallax               = []
parallax_error         = []
parallax_over_error    = []
pmrag                  = []
pmrag_error            = []
pmdecg                 = []
pmdecg_error           = []
radial_velocityg       = []
radial_velocityg_error = []
;
for i=0,n_elements(files)-1 do begin
   file     = files[i]
   data     = read_csv(file,header=gaiaheader,table_header=gaiatableheader)

   idg                    = [idg,data.field03]
   rag                    = [rag,data.field06]
   rag_error              = [rag_error,data.field07]
   decg                   = [decg,data.field08]
   decg_error             = [decg_error,data.field09]
   parallax               = [parallax,data.field10]
   parallax_error         = [parallax_error,data.field11]
   parallax_over_error    = [parallax_over_error,data.field12]
   pmrag                  = [pmrag,data.field13]
   pmrag_error            = [pmrag_error,data.field14]
   pmdecg                 = [pmdecg,data.field15]
   pmdecg_error           = [pmdecg_error,data.field16]
   radial_velocityg       = [radial_velocityg,data.field67]
   radial_velocityg_error = [radial_velocityg_error,data.field68]
endfor
;
;
;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;; READ IN STARS FROM WRIGHT'S DANCE SURVEY ;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsMT91.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91pm=data.idmt91
npm=n_elements(mt91pm)
rah = data.rah & ram = data.ram & ras = data.ras 
decd = data.decd & decm = data.decm & decs = data.decs
pmra = data.pmra & pmdec = data.pmdec
e_pmra = data.e_pmra & e_pmdec = data.e_pmdec
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongpropmo, glatpropmo, 1



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;; PLOT ALL OF THE STARS IN THE GAIA COVERAGE ;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Go from degrees to hrs
ra_hrs = ra /15
;
glactc,ra_hrs,dec,2000,gl,gb,1
syms,1,1,1
plot,gl,gb,/isotropic,psym=8,$
     xtitle='Galactic Longitude',ytitle='Galactic Latitude',$
     charsize=2.5,charthick=2.0,$
     xrange=[xmax,xmin],yrange=[ymin,ymax],/xstyle,/ystyle

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; PLOT THE OB STARS IN CYG OB2 IF KEYWORD IS PASSED ;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

if keyword_set(stars) then begin
   fname='/home/danryb/Cygnus/data/cygnusOB2.dat' & data=' '
   read_table, fname, data=data, /silent
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   nw = n_elements(ra)
   glactc, ra, dec, 2000., glw, gbw, 1
   clr=!yellow
   syms,1,1,1
   oplot,glw,gbw,color=clr,psym=8

; Plot stars from 2017 paper
   fname='/home/danryb/Cygnus/data/newstars/newstars.dat'
   data=' '
   read_table, fname, data=data, /silent
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   num = n_elements(rah)
   glactc, ra, dec, 2000., glb, gbb, 1
   clr=!yellow
   syms,1,1,1
   oplot,glb,gbb,color=clr,psym=8
endif
     

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; PLOT HISTOGRAM OF PARALLAXES IF KEYWORD IS PASSED ;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;
if keyword_set(hist) then begin
   binsize=.05
   nbins=200
   xrange=[-10,10]
   yrange=[0,4e+4]
   xtitle='Parallax (mas)'
   hist_plot,parallax,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=xrange,yrange=yrange
endif   
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
