pro cgpscob2,stars=stars,hii=hii,bar=bar,legend=legend,box=box,circle=circle,$
             help=help,ps=ps
;+
; NAME:
;      CGPSCOB2
;
;   cgpscob2   Canadian Galactic Plane Survey contour over 
;   --------   three color IR image from WISE
;
;     ==================================================================
;     Syntax: cgpscob2,stars=stars,hii=hii,legend=legend,help=help,ps=ps
;     ==================================================================
;
;     KEYWORDS     stars  -  plot OB stars from Kiminki et al. (2007)
;                            and Wright, Drew & Mohr-Smith (2015)
;                  hii    -  plot HII regions from HRDS, summarized in 
;                            WISE catalog of Galactic HII regions 
;                  bar    -  draw a 50pc scale bar
;                  legend -  insert a legend on the plot
;                  box    -  draw a box around concentration of OB stars
;                  circle -  draw a circle around cavity
;                  help   -  gives this help
;                  ps     -  creates a PostScript file
;
;                  
;-
; V8.0 20 July 2016  drr  
;      25 July 2016  drr added stars and hii keywords
;                    
;-
;
on_error,!debug ? 0 : 2
if keyword_set(help) then begin & get_help,'cgpscob2' & return & endif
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
file1 = '/data/dan/CGPS/l74-79_b0-5.fits'
file2 = '/data/dan/CGPS/l74-79_b-3-1.fits'
file3 = '/data/dan/CGPS/l78-83_b0-5.fits'
file4 = '/data/dan/CGPS/l78-83_b-3-1.fits'
reg1 = mrdfits(file1,0,hdr,status=status,/silent)
reg2 = mrdfits(file2,0,hdr,status=status,/silent)
reg3 = mrdfits(file3,0,hdr,status=status,/silent)
reg4 = mrdfits(file4,0,hdr,status=status,/silent)
;
dl=-4.9999994e-03 & db=4.9999994e-03
def_l=(findgen(1024)-513)*dl & def_b=(findgen(1024)-513)*db ; to simplify typing
l1=def_l+7.675e+01 & b1=def_b + 3.000
l2=def_l+7.675e+01 & b2=def_b - 1.000
l3=def_l+8.075e+01 & b3=def_b + 3.00
l4=def_l+8.075e+01 & b4=def_b - 1.000
;
;image=read_png('/data/WISE/ds9.png')
image=read_png('/home/danryb/Cygnus/images/ds9.png')
imageRGB = image[0:2, *,*] 
position=[!p.position[0],!p.position[1],!p.position[2]*.9378,!p.position[3]]
;plotimage,im,position=position,/noerase,/noaxes
plotimage,imageRGB,position=position,/noerase,/noaxes


levels=findgen(75)*13.34+5
xlab='Galactic longitude' & ylab='Galactic Latitude' & size=2.5 & thick=2.5
c_thk=5
contour,reg1,l1,b1,xrange=[83,77],yrange=[-2,2],/xstyle,/ystyle,/isotropic,$
    levels=levels,xtitle=xlab,ytitle=ylab,charsize=size,charthick=thick,$
    ythick=thick,xthick=thick,/noerase,thick=2.0,c_color=!white,c_thick=c_thk
contour,reg2,l2,b2,levels=levels,/overplot,thick=2.0,c_color=!white,c_thick=c_thk
contour,reg3,l3,b3,levels=levels,/overplot,thick=2.0,c_color=!white,c_thick=c_thk
contour,reg4,l4,b4,levels=levels,/overplot,thick=2.0,c_color=!white,c_thick=c_thk
;
; Draw visible (white) axes if printed to a postscript file
if keyword_set(ps) then begin
  axis,xaxis=0,xrange=[83,77],xtitle='',/xstyle,color=!white,xminor=10,$
       xtickname=replicate(' ', 7)
  axis,xaxis=1,xrange=[-2,2],xtitle='',/xstyle,color=!white,xminor=10,$
       xtickname=replicate(' ', 7)
  axis,yaxis=0,xrange=[83,77],xtitle='',/xstyle,color=!white,xminor=10,$
       xtickname=replicate(' ', 7)
  axis,yaxis=1,xrange=[-2,2],xtitle='',/xstyle,color=!white,xminor=10,$
       xtickname=replicate(' ', 7)
endif
;
;lidx1=where(l1 gt 77 and l1 lt 78) & lmin1=min(lidx1) & l1=l1[lidx1] & ln1=n_elements(l1)
;bidx1=where(b1 gt 0. and b1 lt 2.) & bmin1=min(bidx1) & b1=b1[bidx1] & bn1=n_elements(b1)
;lidx2=where(l2 gt 77 and l2 lt 78) & lmin2=min(lidx2) & l2=l2[lidx2] & ln2=n_elements(l2)
;bidx2=where(b2 gt -2 and b2 lt 0.) & bmin2=min(bidx2) & b2=b2[bidx2] & bn2=n_elements(b2)
;lidx3=where(l3 gt 78 and l3 lt 83) & lmin3=min(lidx3) & l3=l3[lidx3] & ln3=n_elements(l3)
;bidx3=where(b3 gt 0. and b3 lt 2.) & bmin3=min(bidx3) & b3=b3[bidx3] & bn3=n_elements(b3)
;lidx4=where(l4 gt 78 and l4 lt 83) & lmin4=min(lidx4) & l4=l4[lidx4] & ln4=n_elements(l4)
;bidx4=where(b4 gt -2 and b4 lt 0.) & bmin4=min(bidx4) & b4=b4[bidx4] & bn4=n_elements(b4)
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
; Add a 50pc scale bar if keyword is passed
if keyword_set(bar) then begin
;   dist=1.4e+03 ; distance to Cyg OB2 in pc (Rygl et al. (2012))
;   dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
   dist=1.37e+03
   theta=atan(50./dist)         ; angle in radians
   theta=theta*!radeg ; angle in degrees
   oplotscale,81.75,-1.75,theta,'50 pc',charsize=1.5,charthick=2.0,thick=2.0,color=!white
endif
;
if keyword_set(circle) then begin 
  ;dist=1.33e+03 & theta=atan(15./dist) & theta=theta*!radeg 
   dist=1.37e+03 & theta=atan(15./dist) & theta=theta*!radeg 
   tvcircle,theta/2.0,80.15,1.05,!green,/data,thick=8
endif
;
; Draw a legend if keyword is passed
if keyword_set(legend) then begin
   syms,1,1,1
   names=['Radio Continuum'] & psym=[0] & colors=[255] & thick=[3]
   if keyword_set(stars) then begin 
      names=[[names],'OB stars'] & psym=[[psym],8] & colors=[[colors],!yellow]
      thick=[[thick],1]
      redpos=[77.5,-1.74] ; al_legend only plots yellow point. Use this to plot red point
   endif
   if keyword_set(hii) then begin 
      names=[[names],'HII Regions'] & psym=[[psym],8] & colors=[[colors],!blue]
      thick=[[thick],1]
      redpos=[77.5,-1.59] 
   endif
   al_legend,names,psym=psym,textcolors=[255],colors=colors,/bottom,$
   background_color=!black,thick=thick,charsize=1.5,charthick=1.5,/right_legend
   syms,1,1.1,1
   if keyword_set(stars) then begin & plots,redpos,psym=8,color=!red & endif
endif
;
if keyword_set(box) then begin 
   x1=79.0 & x2=81.5 & y1=-0.5 & y2=1.5 & boxclr=!yellow & boxthk=7
   plots,x1,y1 & plots,x1,y2,/continue,thick=boxthk,color=boxclr
   plots,x1,y2 & plots,x2,y2,/continue,thick=boxthk,color=boxclr
   plots,x2,y2 & plots,x2,y1,/continue,thick=boxthk,color=boxclr
   plots,x2,y1 & plots,x1,y1,/continue,thick=boxthk,color=boxclr
endif
;
if Keyword_Set(ps) then printoff
;  
!x.crange=oldxcrange
;
return        
end
