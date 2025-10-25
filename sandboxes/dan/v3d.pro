pro v3d,hist=hist,com=com,help=help,ps=ps
;+
; NAME: V3D
;       
;        =========================================================
;        Syntax:v3d,com=com,help=help
;        =========================================================
;
;   v3d -  calculate the three dimensional velocities
;   ------
;
;
;   KEYWORDS:   com - use Comeron's method
;              help - gives this help  
;
;-
; MODIFICATION HISTORY:
;
; V8.0 18 July 2017 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'v3d' & return & endif
;
if Keyword_Set(ps) then printon
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase   
;
;
;
;
if ~keyword_set(hist) then begin
;     Read in the data for all of the stars
;     ===============================================================
;
   fname='/home/danryb/Cygnus/data/ProperMotions/allpm.dat'
   data=' '
   read_table,fname,data=data,/silent
;
   dance_id  = data.dance
   dance_idx = data.idx
   mt91_pm   = data.idmt91
   rah       = data.rah
   ram       = data.ram
   ras       = data.ras
   decd      = data.decd
   decm      = data.decm
   decs      = data.decs
   pmra      = data.pmra
   e_pmra    = data.e_pmra
   pmdec     = data.pmdec
   e_pmdec   = data.e_pmdec
   obage     = data.age
   mass      = data.mass
   npm       = n_elements(dance_id)
;
   ra=tenv(rah,ram,ras)
   dec=tenv(decd,decm,decs)
;
;
;
   fname='/home/danryb/Cygnus/data/kimvel.dat'
   data=' '
   read_table,fname,data=data,/silent
   mt91_rad  = data.mt91
   rah       = data.rah
   ram       = data.ram
   ras       = data.ras
   decd      = data.decd
   decm      = data.decm
   decs      = data.decs
   sptype    = data.sptype
   nobs      = data.nobs
   vavg      = data.vavg
   vmid      = data.vmid
   vh        = data.vh
   vrms      = data.vrms
   e_vavg    = data.e_vavg
   prob      = data.prob
   nrad      = n_elements(mt91_rad)
   

   pm_overlap_ids  = []
   rad_overlap_ids = []
   for i=0,nrad-1 do begin
      mt91_id = mt91_rad[i]
      if where(mt91_pm eq mt91_id) ge 0 then begin
         pm_overlap_ids  = [pm_overlap_ids,where(mt91_pm eq mt91_id)]
         rad_overlap_ids = [rad_overlap_ids,i]
      endif
   endfor
;
;
;
   overlap          = where(pm_overlap_ids ge 0)
   n_o              = n_elements(overlap)
   pm_overlap_ids   = pm_overlap_ids[overlap]
   rad_overlap_ids  = rad_overlap_ids[overlap]
;
;
   masyr2kms = 6.49445
;
;
   fname='/home/danryb/Cygnus/data/ProperMotions/v3d.dat'
   openw,unit,fname,/get_lun
   printf,unit,'Three-dimensional velocities of OB stars in Cyg OB2'
;
   headfmt = '(a4,2x,a4,4x,a5,2x,a4,4x,a3)'
   printf,unit,'MT91','pmra','pmdec','vrad','v3d',format=headfmt
;
   unitsfmt='(a2,4x,a6,2x,a6,1x,a4,4x,a4)'
   printf,unit,'id','mas/yr','mas/yr','km/s','km/s',format=unitsfmt
;
   fmt='(i3,1x,f7.2,1x,f7.2,1x,f7.2,1x,f7.2)'
   v_3d=[]
   for i=0,n_o - 1 do begin
      pm_idx  = pm_overlap_ids[i]
      rad_idx = rad_overlap_ids[i]
      vra     = masyr2kms * pmra[pm_idx]
      vdec    = masyr2kms * pmdec[pm_idx]
      vrad    = vmid[rad_idx]
      v_3d    = [v_3d,sqrt(vra^2 + vdec^2 + vrad^2)]
      printf,unit,mt91_pm[pm_idx],pmra[pm_idx],pmdec[pm_idx],$
             vmid[rad_idx],v_3d[i],format=fmt
   endfor
;
;   
   free_lun,unit
;
endif else begin
;
   fname = '/home/danryb/Cygnus/data/ProperMotions/3d/V3D.dat'
   data  = ' '
   read_table,fname,data=data
   v_3d = data.v3d

   ylab='N'
   vlab=textoidl('Velocity (kms^{-1})')
   title=''   ;'Velocity Distribution of Stars in Cyg OB2'
   bin = 5
   xrange=[0,140]
   yrange = [0,10]
   thick=2
   charthick=2
   charsize=2
   nbins=100
   hist_plot,v_3d,binsize=bin,nbins=nbins,$
             xrange=xrange,yrange=yrange,xtitle=vlab,$
             ytitle=ylab,title=title,thick=thick,xthick=thick,$
             ythick=thick,charthick=charthick,charsize=charsize

;   
endelse
;
if Keyword_Set(ps) then printoff
;
return
end
