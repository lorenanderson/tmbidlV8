pro coorigins,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
            dense=dense,minnp=minnp,help=help,ps=ps
;+
; NAME: COORIGINS
;       
;        =========================================================
;        Syntax:coorigins,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                       help=help,ps=ps
;        =========================================================
;
;   coorigins - plot where the stars with proper motions in Cyg OB2
;   -------   originate from
;
;
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees
;              xmax - maximum desired Galactic Longitude in degrees             
;              ymin - minimum desired Galactic Latitude in degrees
;              ymax - maximum desired Galactic Latitude in degrees
;             dense - plot only the stars coming from the densest ne
;                       regions in the CGPS
;             minnp - minimum column density to qualify a regions as high
;                       density. The default is 2e20 cm^-3. Must be used
;                       with dense keyword
;              help - gives this help
;                ps - creates .ps file 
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
if Keyword_Set(help) then begin & get_help,'coorigins' & return & endif 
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
;
; Read and plot stars from Wright et al 2016 proper motion survey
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
;
; Read and plot stars from Wright et al 2015 not in the Kiminki RV paper
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
age = data.age
mass = data.mass
sptype = data.sptype
;
overlap=fltarr(npm) ; An array that will indicate stars are in both data sets
for i=0,npm-1 do begin ; Kiminki data
    num=mt91pm[i]
    for j=0,nw-1 do begin ; Wright data
        ; For values which are in both data sets, set overlap to 1
        if mt91w[j] eq num then overlap[i]=j
   endfor
endfor
;
age=age[overlap]
mass=mass[overlap]
sptype=sptype[overlap]
;
;
;
;
;
propmo_count = 0 ; keep track of how many stars with proper motion data
;
plotgl=fltarr(npm) & plotgb=fltarr(npm)
plotpmra=fltarr(npm) & plotpmdec=fltarr(npm)
plotglnewra=fltarr(npm) & plotgbnewra=fltarr(npm)
plotglnewdec=fltarr(npm) & plotgbnewdec=fltarr(npm)
plotvrad=fltarr(npm)
plotmt91=fltarr(npm)
;
for i=0,npm-1 do begin
         idx=min(where(plotpmdec eq 0));min(where(plotvrad eq 0))
         plotmt91[idx]=mt91pm[i]
         plotgl[idx]=glongpropmo[i] & plotgb[idx]=glatpropmo[i]
         plotpmra[idx]=pmra[i] & plotpmdec[idx]=pmdec[i]
         vscale=1
         newra=ra[i]*15 + vscale*pmra[i]/3600. & newdec=dec[i] + vscale*pmdec[i]/3600.
         euler,newra,dec[i],newglra,newgbra,1
         plotglnewra[idx]=newglra & plotgbnewra[idx]=newgbra
         euler,ra[i]*15,newdec,newgldec,newgbdec,1
         plotglnewdec[idx]=newgldec & plotgbnewdec[idx]=newgbdec
endfor
;
;
;
;
;
syms,1,0,1
;
; Set l and b ranges
;xmin=79.5 & xmax=81 & ymin=0 & ymax=1.5
if ~keyword_set(xmin) then xmin=79.0
if ~keyword_set(xmax) then xmax=82.0
if ~keyword_set(ymin) then ymin=-0.5
if ~keyword_set(ymax) then ymax=2.0
plot,plotgl,plotgb,xrange=[xmax,xmin],yrange=[ymin,ymax],/isotropic,$
     title="Velocities in Cyg OB2",xtitle="Galactic Latitude",$
     ytitle="Galactic Longitude",charsize=2,charthick=2,psym=8,/xstyle,/ystyle
;
;
;
;
;
; Read in CfA 1.2m data
infile ='/data/co/mini/DHT10_Cygnus_interp.fits'
mini=mrdfits(infile,0,hdr,status=status,/silent)
;
v0  = -1.128982E+02 & dv =  6.501820E-01 & vlsr=findgen(256) & vlsr=vlsr*dv + v0
gl0 = 8.700000E+01  & dl = -1.250000E-01 & gl=findgen(121) & gl=gl*dl + gl0
gb0 = -4.000000     & db = +1.250000E-01 & gb=findgen(73) & gb=gb*db + gb0
;
bzero  = 5.839462E+00 & bscale = 2.109709E-04
;
; Take care of longitude (x) and latitude (y) ranges
gl_idx=where(gl ge xmin and gl le xmax) & gl=gl[gl_idx] & nl=n_elements(gl)
gb_idx=where(gb ge ymin and gb le ymax) & gb=gb[gb_idx] & nb=n_elements(gb)
xmn=min(gl_idx) & ymn=min(gb_idx)
;
;
;
ncfa=make_array(nl,nb)     ; Array for contour
for i=0,nl-1 do begin
    for j =0,nb-1 do begin
       x=mini[*,i+xmn,j+ymn] ; grab velocities
       idx=where(x eq -32768, count) ; identify invalid values
       spect=float(x)*bscale+bzero ; convert to km/s
       if count ne 0 then spect[idx]=0 ; set invalid values to 0 
       sumspect=total(spect) ; integrate
       wco=sumspect*dv
       ncfa[i,j]=wco
     endfor
endfor
;
xco=2.e20 ; Value accepted in Heyer & Dame A&A paper
z=where(ncfa lt 0.000) & ncfa[z]=0.000
Nh2=xco*ncfa ; N_H2 = X_CO * W_CO
Np=2.*Nh2    ; N_protons = N_HI + 2*N_H2
;
mn=min(Np) & mx=max(Np) ; gradient color based only on velocities on plot
lines=100. & spacing=(mx-mn)/(lines-3.)
levels=(mn-spacing)+findgen(lines)*spacing -3
;
colors=findgen(lines)*2.45 
xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
title = 'Emission in Cyg OB2'
;
contour,Np,gl,gb,levels=levels,/overplot,/fill,c_colors=colors
;
;
;
;
;
; Fix axes
axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 7),xtitle='',xthick=2.5,/xstyle
axis,xaxis=1,xrange=[xmax,xmin],xtickname=replicate(' ', 7),xtitle='',xthick=2.5,/xstyle
axis,yaxis=0,xrange=[ymax,ymin],ytickname=replicate(' ', 7),ytitle='',ythick=2.5,/ystyle
axis,yaxis=1,xrange=[ymax,ymin],ytickname=replicate(' ', 7),ytitle='',ythick=2.5,/ystyle
;
;
;
;
;
scale=1e3
scale=scale*age
;
; Plot lines showing the velocity across the sky, vra+vdec
count=0 ; to keep track of how many stars aren't on the plot
totaldensecount=0 ; to keep track of how many stars are on the plot with dense keyword
threshhold_np=2e20                             ;\ 
if keyword_set(minnp) then threshhold_np=minnp ; \-> used to set minimum density 
for i=0,npm -1 do begin
      newlpt=plotgl[i] - (plotglnewdec[i]-plotgl[i])*scale[i] - (plotglnewra[i]-plotgl[i])*scale[i]
      newbpt=plotgb[i] - (plotgbnewdec[i]-plotgb[i])*scale[i] - (plotgbnewra[i]-plotgb[i])*scale[i]
      vskycolor=!green
      case keyword_set(dense) of
         0: begin
            if (newlpt gt xmin and newlpt lt xmax and newbpt gt ymin and newbpt lt ymax) then begin
            plots,plotgl[i],plotgb[i] & plots,newlpt,newbpt,/continue,color=vskycolor
            endif else begin
               count=count+1
            endelse
            end
         1: begin
            densecount=0
            near_ne_avg=0
            nearlmax=newlpt + 0.2 & nearlmin=newlpt - 0.2
            nearbmax=newbpt + 0.2 & nearbmin=newbpt -0.2
            lidx=where(gl lt nearlmax and gl gt nearlmin)
            bidx=where(gb lt nearbmax and gb gt nearbmin)
            glnear=gl[lidx] & gbnear=gb[bidx]
            Npnear=Np[min(lidx):max(lidx),min(bidx):max(bidx)]
            if (n_elements(glnear) gt 1 and n_elements(gbnear) gt 1) then begin
               densecount=1
               near_np_avg=avg(Npnear)
               print,near_np_avg
            endif
            ;
            if (densecount gt 0 and $
                (newlpt gt xmin and newlpt lt xmax and newbpt gt ymin and newbpt lt ymax))$
            then begin
               ;totaldensecount=totaldensecount+1
               if near_np_avg gt threshhold_np then begin
                  totaldensecount=totaldensecount+1
                  plots,plotgl[i],plotgb[i] & plots,newlpt,newbpt,/continue,color=vskycolor
                  endif
            endif else begin
               count=count+1
            endelse
            end
      endcase
endfor
;
if count gt 0 then begin
   fmt='(a9,1x,i3,1x,a27)'
   print,"There are",count,"stars out of the plot range",format=fmt
endif   
;
if keyword_set(dense) then begin
   fmt='(a9,1x,i3,1x,a43,1x,e8.2,1x,a5)'
   print,"There are",totaldensecount,$
         "stars originating from regions with Np over",$
         threshhold_np,"cm^-2",format=fmt
endif   




print,avg(Np)
;
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
