pro gaiaob,write=write,help=help,ps=ps
;+
; NAME: GAIAOB             
;       
;        ============================================================
;        Syntax:gaiaob,write=write,help=help,ps=ps
;        ============================================================
;
;   gaiaob  - Find GAIA data for OB stars in Cyg OB2
;   -------
;
;
;   KEYWORDS: write - write the stars to a file
;                        (/home/danryb/Cygnus/data/GAIA/near/gaianear.dat'
;              help - gives this help
;                ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 30 April 2018 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'gaiaob' & return & endif 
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

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;; READ THE OB STARS IN CYG OB2 (WRIGHT, BERLANAS) ;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

ob_ra  = []
ob_dec = []


fname='/home/danryb/Cygnus/data/cygnusOB2.dat' & data=' '
read_table, fname, data=data, /silent
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
raw = tenv(rah, ram, ras)
decw = tenv(decd, decm, decs)


fname='/home/danryb/Cygnus/data/newstars/newstars.dat'
data=' '
read_table, fname, data=data, /silent
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
rab = tenv(rah, ram, ras)
decb = tenv(decd, decm, decs)

raw = raw*15
rab = rab*15

ob_ra  = [raw,rab]
ob_dec = [decw,decb]



nstars = n_elements(ob_ra)

;;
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
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;; FIND THE GAIA STARS CLOSE TO THE OB STARS ;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

near_ob = []
max_idx = fltarr(nstars)

for i=0,nstars-1 do begin
   ra  = ob_ra[i]
   dec = ob_dec[i]

   buffer = 1./150. ; spacing in deg from star
   
   near       = where((ra - rag)^2 + (dec - decg)^2 lt buffer^2)
   near_ob    = [near_ob,near]
   max_idx[i] = n_elements(near) - 1  
endfor
ngaia     = n_elements(near_ob)
near_idg                    = idg[near_ob]
near_rag                    = rag[near_ob]
near_rag_error              = rag_error[near_ob]
near_decg                   = decg[near_ob]
near_decg_error             = decg_error[near_ob]
near_parallax               = parallax[near_ob]
near_parallax_error         = parallax_error[near_ob]
near_parallax_over_error    = parallax_over_error[near_ob]
near_pmrag                  = pmrag[near_ob]
near_pmrag_error            = pmrag_error[near_ob]
near_pmdecg                 = pmdecg[near_ob]
near_pmdecg_error           = pmdecg_error[near_ob]
near_radial_velocityg       = radial_velocityg[near_ob]
near_radial_velocityg_error = radial_velocityg_error[near_ob]

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;; PLOT THE OB STARS AND THEIR NEIGHBORS ;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
syms,1,1,1

ob_ra    = ob_ra / 15.
near_rag = near_rag / 15.

plot,[83,77],[-2,3],/nodata,xrange=[83,77],$
     /xstyle,/ystyle,thick=2,$
     xtitle='Galactic Longitude',ytitle='Galactic Latitude',$
     charsize=2.5,charthick=2.0

glactc, near_rag, near_decg, 2000, g_gl, g_gb, 1
oplot, g_gl, g_gb, psym=8, color=!blue

glactc, ob_ra, ob_dec, 2000, ob_gl, ob_gb, 1
oplot, ob_gl, ob_gb, psym=8, color=!yellow

;
;
print,'There are',nstars,'OB stars in Cyg OB2'
print,'There are',ngaia, 'GAIA targets within .0067 as of an OB star'
;
;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; WRITE THE NEARBY STARS TO A FILE IF KEYWORD IS PASSED ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
if keyword_set(write) then begin
   fname='/home/danryb/Cygnus/data/GAIA/near/gaianear.dat'
   openw,unit,fname,/get_lun
   printf,unit,'GAIA objects near OB stars in Cyg OB2'
;
;   headfmt = '(a4,2x,a4,4x,a5,2x,a4,4x,a3)'
;   printf,unit,'MT91','pmra','pmdec','vrad','v3d',format=headfmt
;
;   unitsfmt='(a2,4x,a6,2x,a6,1x,a4,4x,a4)'
;   printf,unit,'id','mas/yr','mas/yr','km/s','km/s',format=unitsfmt

   headfmt='(a2,1x,a2,1x,2x,1x,a2,1x,a8,1x,a3,1x,a9,1x,a8,1x,a14,1x,a19,1x,a4,1x,a10,1x,a5,1x,a11,1x,a15,1x,a21)'
   printf,unit,$
          'id',$
          'gl',$
          'gb',$
          'ra',$                   
          'ra_error',$             
          'dec',$                  
          'dec_error',$            
          'parallax',$              
          'parallax_error',$        
          'parallax_over_error',$   
          'pmra',$                 
          'pmra_error',$           
          'pmdec',$                
          'pmdec_error',$          
          'radial_velocity',$
          'radial_velocity_error',$
          format=headfmt
   



   unitsfmt='(a2,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a6,1x,a6,1x,a6,1x,a6,1x,a4,1x,a4)'
   printf,unit,$
          'id',$
          'deg',$
          'deg',$
          'deg',$
          'deg',$
          'deg',$
          'deg',$
          'mas',$
          'mas',$
          'mas',$
          'mas/yr',$
          'mas/yr',$
          'mas/yr',$
          'mas/yr',$
          'km/s',$
          'km/s',$
          format=unitsfmt
;
   fmt='(i19,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x)'
   for i=0,ngaia - 1 do begin
      printf,unit,$
             near_idg[i],$
             g_gl[i],$
             g_gb[i],$
             near_rag[i],$                   
             near_rag_error[i],$             
             near_decg[i],$                  
             near_decg_error[i],$            
             near_parallax[i],$              
             near_parallax_error[i],$        
             near_parallax_over_error[i],$   
             near_pmrag[i],$                 
             near_pmrag_error[i],$           
             near_pmdecg[i],$                
             near_pmdecg_error[i],$          
             near_radial_velocityg[i],$      
             near_radial_velocityg_error[i],$
             format=fmt
   endfor

   free_lun,unit
endif

;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
