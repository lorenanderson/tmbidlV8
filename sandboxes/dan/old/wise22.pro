pro wise22,stars=stars,hii=hii,legend=legend,cgps=cgps,help=help,ps=ps
;+
; NAME:
;      WISE22
;
;   wise22    Plot grayscale image of WISE 22-micron radio emission
;   ------    with Cyg OB2 OB stars and HRDS HII regions
;
;     ==================================================
;     Syntax: wise22,stars=stars,hii=hii,help=help,ps=ps
;     ==================================================
;
;     KEYWORDS     stars  -  plot OB stars from Kiminki et al. (2007)
;                            and Wright, Drew & Mohr-Smith (2015)
;                  hii    -  plot HII regions from HRDS, summarized in 
;                            WISE catalog of Galactic HII regions 
;                  legend -  draw a legend for the plot
;                  cgps   -  draw radio emission contours using data
;                            from Canadian Galactic Plane Survey                   
;                  help   -  gives this help
;                  ps     -  creates a PostScript file
;
;                  
;-
; V8.0 26 July 2016  drr  
;      28 July 2016  drr added keywords legend and cgps              
;-
;
on_error,!debug ? 0 : 2
if keyword_set(help) then begin & get_help,'wise22' & return & endif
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
; Set up axes properly before using axis
x=findgen(10) & y=x*x
xlab='Galactic longitude' & ylab='Galactic Latitude' & size=2.5 & thick=2.5
plot,x,y,xrange=[83,77],yrange=[-2,2],/isotropic,/xstyle,/ystyle,$
    xtitle=xlab,ytitle=ylab,charsize=size,charthick=thick
;
image=read_png('/data/WISE/wise22um.png')
image=image[0:2, *,*] 
position=[!p.position[0],!p.position[1],!p.position[2]*.9378,!p.position[3]]
;plotimage,im,position=position,/noerase,/noaxes
plotimage,image,position=position,/noerase,/noaxes,/isotropic


levels=findgen(75)*13.34+5

;

axis,xaxis=0,xrange=[83,77],xtitle='',/xstyle,color=!white,xminor=10,xthick=2.0,$
     xtickname=replicate(' ', 7)
axis,xaxis=1,xrange=[83,77],xtitle='',/xstyle,color=!white,xminor=10,xthick=2.0,$
     xtickname=replicate(' ', 7)
axis,yaxis=0,yrange=[-2,2],ytitle='',/xstyle,color=!white,yminor=10,ythick=2.0,$
     ytickname=replicate(' ', 7)
axis,yaxis=1,yrange=[-2,2],ytitle='',/xstyle,color=!white,yminor=10,ythick=2.0,$
     ytickname=replicate(' ', 7)
;
if keyword_set(cgps) then begin
   file1 = '/data/dan/CGPS/l74-79_b0-5.fits'
   file2 = '/data/dan/CGPS/l74-79_b-3-1.fits'
   file3 = '/data/dan/CGPS/l78-83_b0-5.fits'
   file4 = '/data/dan/CGPS/l78-83_b-3-1.fits'
   reg1 = mrdfits(file1,0,hdr,status=status,/silent)
   reg2 = mrdfits(file2,0,hdr,status=status,/silent)
   reg3 = mrdfits(file3,0,hdr,status=status,/silent)
   reg4 = mrdfits(file4,0,hdr,status=status,/silent)
   dl=-4.9999994e-03 & db=4.9999994e-03
   def_l=(findgen(1024)-513)*dl & def_b=(findgen(1024)-513)*db ; to simplify typing
   l1=def_l+7.675e+01 & b1=def_b + 3.000
   l2=def_l+7.675e+01 & b2=def_b - 1.000
   l3=def_l+8.075e+01 & b3=def_b + 3.00
   l4=def_l+8.075e+01 & b4=def_b - 1.000
   levels=findgen(75)*13.34+5
   colour=!white
   cthick=3.0
   contour,reg1,l1,b1,levels=levels,/overplot,thick=2.0,c_color=colour,c_thick=cthick
   contour,reg2,l2,b2,levels=levels,/overplot,thick=2.0,c_color=colour,c_thick=cthick
   contour,reg3,l3,b3,levels=levels,/overplot,thick=2.0,c_color=colour,c_thick=cthick
   contour,reg4,l4,b4,levels=levels,/overplot,thick=2.0,c_color=colour,c_thick=cthick
endif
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
  glactc, ra, dec, 2000., glong, glat, 1
  syms,1,1,1
  oplot,glong,glat,psym=8,color=!yellow
  ;  
  ; Read and plot stars from Wright et al 2015 not in the Kiminki RV paper
  fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
  read_table, fname, data=data, /silent
  mt91w=data.mt91
  nw=n_elements(mt91w)
  rah = data.rah & ram = data.ram & ras = data.ras
  decd = data.decd & decm = data.decm & decs = data.decs
  sptype = data.sptype
  ;
  overlap=fltarr(nw) ; An array that will indicate stars are in both data sets
  for i=0,nw-1 do begin ; Kiminki data
      num=mt91w[i]
      for j=0,n-1 do begin ; Wright data
          ; For values which are in both data sets, set overlap to 1
          if mt91[j] eq num then begin & overlap[i]=1 & endif
      endfor
  endfor
  ;
  onlyw=where(overlap ne 1) ; Identify stars that aren't in the Kiminki data set
  rah=rah[onlyw] & ram=ram[onlyw] & ras=ras[onlyw]
  decd=decd[onlyw] & decm=decm[onlyw] & decs=decs[onlyw] 
  ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
  glactc, ra, dec, 2000., glongw, glatw, 1
  syms,1,1,1
  oplot,glongw,glatw,psym=8,color=!red
endif
;
if keyword_set(hii) then begin 
  ; Read and plot WISE HII regions on map
  fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
  read_table, fname, data=data, /silent
  glong=data.glong
  glat=data.glat
  vlsr=data.vlsr
  neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
  ;
  cyg=where(glong gt 77. and glong lt 83. and glat gt -2. and glat lt 2.)
  glong=glong[cyg] & glat=glat[cyg] & vlsr=vlsr[cyg] 
  syms,1,1,1
  oplot, glong, glat, psym=8, color=!blue
endif
;
; Add a 50pc scale bar by calculating physicsal distance
;dist=1.4e+03 ; distance to Cyg OB2 in pc (Rygl et al. (2012) with an error +/- .08
;dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015)
dist=1.37e+03
theta=atan(50./dist)            ; angle in radians
theta=theta*!radeg ; angle in degrees
oplotscale,81.75,-1.75,theta,'50 pc',charsize=1.5,charthick=2.0,thick=2.0,color=!white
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
  glactc, ra, dec, 2000., glong, glat, 1
  syms,1,1,1
  oplot,glong,glat,psym=8,color=!yellow
  ;  
  ; Read and plot stars from Wright et al 2015 not in the Kiminki RV paper
  fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
  read_table, fname, data=data, /silent
  mt91w=data.mt91
  nw=n_elements(mt91w)
  rah = data.rah & ram = data.ram & ras = data.ras
  decd = data.decd & decm = data.decm & decs = data.decs
  sptype = data.sptype
  ;
  overlap=fltarr(nw) ; An array that will indicate stars are in both data sets
  for i=0,nw-1 do begin ; Kiminki data
      num=mt91w[i]
      for j=0,n-1 do begin ; Wright data
          ; For values which are in both data sets, set overlap to 1
          if mt91[j] eq num then begin & overlap[i]=1 & endif
      endfor
  endfor
  ;
  onlyw=where(overlap ne 1) ; Identify stars that aren't in the Kiminki data set
  rah=rah[onlyw] & ram=ram[onlyw] & ras=ras[onlyw]
  decd=decd[onlyw] & decm=decm[onlyw] & decs=decs[onlyw] 
  ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
  glactc, ra, dec, 2000., glongw, glatw, 1
  syms,1,1,1
  oplot,glongw,glatw,psym=8,color=!red
endif
;
if keyword_set(hii) then begin 
  ; Read and plot WISE HII regions on map
  fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
  read_table, fname, data=data, /silent
  glong=data.glong
  glat=data.glat
  vlsr=data.vlsr
  neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
  ;
  cyg=where(glong gt 77. and glong lt 83. and glat gt -2. and glat lt 2.)
  glong=glong[cyg] & glat=glat[cyg] & vlsr=vlsr[cyg] 
  syms,1,1,1
  oplot, glong, glat, psym=8, color=!blue
endif
;
; Draw a legend if keyword is passed
if keyword_set(legend) then begin
   syms,1,1,1
   v=textoidl('V_{LSR}')
   known='Stars with known '+v
   unknown='Stars without known '+v
   wise='HII Regions'
   names=[] & psym=[] & colors=[] 
   if keyword_set(stars) then begin 
      names=[[names],known,unknown] & psym=[[psym],8,8] & colors=[[colors],!yellow,!red]
   endif
   if keyword_set(hii) then begin 
      names=[[names],wise] & psym=[[psym],8] & colors=[[colors],!blue]
   endif
   ; Make sure there is something to include in the legend
   if keyword_set(stars) or keyword_set(hii) then begin 
      al_legend,names,colors=colors,psym=psym,/right_legend,/bottom,$
          background_color=!gray,charsize=1.5
   endif
endif
;
if Keyword_Set(ps) then printoff
;  
!x.crange=oldxcrange
;
return        
end
