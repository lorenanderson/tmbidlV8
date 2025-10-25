pro lablvbcob2,glatitude,vmin=vmin,vmax=vmax,stars=stars,hii=hii,help=help,ps=ps
;+
; NAME:
;      LABLVCOB2
;
;   lablvcont   Makes longitude-velocity contour of CO total integrated  
;   ---------   intensity map for a given Galactic latitude (glatitude)
;               for Cyg X 1.2m CfA mini CO data set 
;
;     =========================================================================
;     Syntax: lablvcob2,glatitude,vmin=vmin,vmax=vmax,stars=stars,hii=hii,help=help,ps=ps
;     =========================================================================
;
;    PARAMETERS    glatitude - latitude to be summed over
;
;
;     KEYWORDS     vmin    - minimum velocity to be plotted
;                  vmax    - maximum velocity to be plotted
;                  stars   - plot OB stars from Kiminki et al. (2007)
;                  hii     - plot HII regions from HRDS, summarized in 
;                            WISE catalog of Galactic HII regions 
;                  help    - gives this help
;                  ps      - creates a PostScript file
;
;                  
;-
; V8.0 19 July 2016  drr
;                    
;-
;
on_error,!debug ? 0 : 2
npar=n_params()
gberr="Please enter a single value for Galactic latitude between "+$
      "-4 degrees and 5 degrees"
case npar of
          1: if glatitude lt -4. or glatitude gt 5. then begin & print, gberr & return $
                                                                              & endif
          else: print, gberr
endcase
if keyword_set(help) or npar ne 1 then begin & get_help,'lablvbcob2' & return & endif
;
oldxcrange=!x.crange
;
if Keyword_Set(ps) then printon
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
infile ='/data/hi/lab/lab.fit'
lab=mrdfits(infile,0,hdr,status=status,/silent)
;
; Define longitude, latitude, and velocity arrays
gl0=1.800e2 & dl=-5.000e-1 & gl=findgen(721) & gl=gl0+gl*dl
gb0=-9.000e1 & db=5.000e-1 & gb=findgen(361) & gb=gb0+gb*db
vlsr0=-4.586045262155e2 & d_vlsr=1.030571969000 & vlsr=findgen(891) 
vlsr=vlsr0+vlsr*d_vlsr
;
; Set CygOB2 range
xmin=77.000 & xmax=83.000 
ymin=-2.000 & ymax=2.000
;
; Take care of scaling for each pixel (bzero and bscale given in header)
b0=7.000e1 & bscale=2.500e-3
;
; Take care of longitude and latitude range
gl_idx=where(gl ge xmin and gl le xmax) & gl=gl[gl_idx] & xmn=min(gl_idx)
gb_idx=where(gb ge ymin and gb le ymax) & gb=gb[gb_idx] & ymn=min(gb_idx)
xrange=n_elements(gl)
xmn=min(gl_idx) & ymn=min(gb_idx)
print,max(gb),min(gb)
print,max(gl),min(gl)
print,xrange
;
diff=gb-glatitude
mindiff=min(abs(diff))
ib=where(abs(diff) eq mindiff)
;
arr=make_array(xrange,891)
;
for i=0,xrange-1 do begin
     for j=0,890 do begin
       x=lab[xmn+i,ymn+ib,j]
       x=x[gb_idx]
       idx=where(x eq -32768, count)
       spect=float(x)*bscale+b0
       if count ne 0 then spect[idx]=0 
       sumspect=total(spect)
       inthi=sumspect*db
       arr[i,j]=inthi
   endfor
  endfor
;
lines=40 & levels=fltarr(lines)+1
for i=0,lines-2 do begin & levels[i+1]=levels[i]*1.23 & endfor
colors=fltarr(lines)
colors=findgen(lines)*6
c_thick=findgen(lines)*.15
;
xlab='Galactic Longitude [deg]'
;ylab='VLSR [km/s]' 
vlab=textoidl('V_{LSR} [kms^{-1}]')
title='HI Emission in Cygnus OB2'
thick=2.5
;
if ~keyword_set(vmin) then begin & vmin=-50 & endif
if ~keyword_set(vmax) then begin & vmax=20 & endif
;
print,min(arr),max(arr)
;
;contour,arr,gl,vlsr,/xstyle,/ystyle,min_value=min,levels=levels+150,c_thick=c_thick, $
;   c_colors=colors,xrange=[xmax,xmin],yrange=[vmin,vmax],xtitle=xlab,ytitle=vlab,$
;   title=title,charsize=2.0,charthick=thick,xthick=thick,$
;   ythick=thick,xminor=5
;contour,arr,gl,vlsr,/xstyle,/ystyle,min_value=min,$
;   levels=findgen(70)*.1-1.5,c_thick=c_thick, $
;   c_colors=findgen(80)*3,xrange=[xmax,xmin],yrange=[vmin,vmax],$
;   xtitle=xlab,ytitle=vlab,title=title,$
;   charsize=2.0,charthick=thick,xthick=thick,ythick=thick,xminor=5
contour,arr,gl,vlsr,/xstyle,/ystyle,yrange=[-50,20],nlevels=20,c_labels=fltarr(20)+1;,min_value=min,$
;   levels=findgen(70)*.1-1.5,c_thick=c_thick, $
;   c_colors=findgen(80)*3,xrange=[xmax,xmin],yrange=[vmin,vmax],$
;   xtitle=xlab,ytitle=vlab,title=title,$
;   charsize=2.0,charthick=thick,xthick=thick,ythick=thick,xminor=5

;
if keyword_set(stars) then begin
  ;
  ; Table of velocities for stars in Kiminki paper, with positions 
  ;   as listed in Wright et al 2015
  fname='/home/danryb/Cygnus/data/kimvel.dat' & data=' ' 
  read_table, fname, data=data, /silent
  mt91=data.mt91
  n=n_elements(mt91)
  vavg=data.vavg 
  rah = data.rah & ram = data.ram & ras = data.ras 
  decd = data.decd & decm = data.decm & decs = data.decs
  sptype = data.sptype
  ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
  ; Convert Vhelio to VLS-- use helio2lsr, which needs decimal degrees 
  radecimal=15.*rah + .25*ram + (1./240.)*ras ; decimal degrees
  helio2lsr,vavg,vlsr,ra=radecimal,dec=dec,g=g
  glactc, ra, dec, 2000., glong, glat, 1
  syms,1,1,1
  oplot,glong,vlsr,psym=8,color=!yellow
endif
;
if keyword_set(hii) then begin 
  ; Read and plot WISE HII regions on map
  fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
  read_table, fname, data=data, /silent
  glong=data.glong
  glat=data.glat
  vlsr=data.vlsr
  cyg=where(glong gt 77. and glong lt 83. and glat gt -2. and glat lt 2.)
  glong=glong[cyg] & glat=glat[cyg] & vlsr=vlsr[cyg] 
  sane=where(vlsr gt -900) 
  glong=glong[sane] & glat=glat[sane] & vlsr=vlsr[sane] 
  syms,1,1,1
  oplot, glong, vlsr, psym=8, color=!blue
endif
;
if Keyword_Set(ps) then printoff
;  
!x.crange=oldxcrange
;
return        
end
