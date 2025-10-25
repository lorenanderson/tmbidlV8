pro lvplot,help=help,ps=ps,fileps=fileps,label=label,compare=compare,oz=oz,fatca=fatca, $
           lmin=lmin,lmax=lmax,bmin=bmin,bmax=bmax,vmin=vmin,vmax=vmax,quads=quads, $
           bar=bar,arms=arms,vt=vt,ring=ring,kpc3=kpc3,all=all,circle=circle,tags=tags
;+
; NAME
;       LVPLOT
;
;  ============================================================================================
;  Syntax: lvplot,help=help,ps=ps,fileps=fileps,label=label,compare=compare,oz=oz,fatca=fatca, $
;          lmin=lmin,lmax=lmax,bmin=bmin,bmax=bmax,vmin=vmin,vmax=vmax,quads=quads,tags=tags, $
;          bar=bar,arms=arms,vt=vt,ring=ring,kpc3=kcp3,all=all,circle=circle
;  ============================================================================================
;
;   lvplot  Plot points in L-V space.
;   ======  Currently creates L_V map for WISE Catalog HII Regions 
;           CHANGED 27apr2020 Uses wise_hii_V1.3alpha_hrds.dat
;
;           Uses:  /mnt/drang/data/all_hii_lv.txt 
;
;           DEFAULT axis range:  +/- 180. deg Lgal +/- 150 km/s Vlsr
;
;   =========> CANNOT use keywords PS and FILEPS simultaneously
;
;   KEYWORDS   HELP    - if set gives this help
;              PS      - if set opens .ps file with default name
;              FILEPS  - if set opens .ps file with FILEPS name
;              CIRCLE  - if set leaves Lgal range 0 to 360 degrees
;              LMIN    - if set sets Lgal plot minimum in degrees
;              LMAX    - if set sets Lgal plot maximum in degrees
;              BMIN    - if set sets Bgal plot minimun in degrees
;              BMAX    - if set sets Bgal plot maximum in degrees
;                        DEFAULTS are Lgal  +/- 180 deg Bgal +/- 90 deg
;              VMIN    - if set sets Vlsr plot minimum in km/s
;              VMAX    - if set sets Vlsr plot maximum in km/s
;                        DEFAULT is +/- 250 km/sec
;              LABEL   - if set sets plot title
;              QUADS   - if set labels Galactic quadrants
;              OZ      - if set shows GBT horizon Dec -45 deg 
;              FATCA   - if set show ATCA discoveries as red rectangles
;              BAR     - if set shows bar locus
;              TAGS    - if set points to L-V features with labels 
;              ARMS    - if set shows spiral arm/bar loci 
;              VT      - if set shows terminal velocity locus
;              RING    - if set shows Cohen & Davies Ring
;              KPC3    - if set shows Near and Far 3kpc Arm loci
;              ALL     - if set invokes \arms, \vt, \ring, \kpc3
;              COMPARE - if set overplots HII regions from
;                        HRDS ApJLett sample which is:
;   /idl/idl/hii/lda/master.survey.table data and Paladini et al.
;   processed via tableGBT.pro and tablePaladini.pro concatenated into:
;   /data/hii/Survey.dat
;-
; v6.1 8Feb2010 TMB 
;     24feb2010 tmb heavily modified and prettied up
;     29may2014 tmb version for galactic structure opus 
; v7.1 13jun2014 tmb modified original code done for HRDS ApJLett
;                    into a general purpose .pro 
;      19jun2014 tmb/tvw/lda  added GBT WISE extension preliminary data
;  22jun2014 tmb made LPplot.pro from previous WISE_LV_map.pro to be general
;                added keywords: lmin,lmax,vmin,vmax,label,quads 
;  25jun2014 tmb addes keywords: bmin,bmax,circle
;  04jul2014 tmb/tvw changed to input appropriate data files
;                    added LDA's 'draft' version of multi-velocity
;                    component sources...
;  25nov2014 tmb  adjusted for ATCA SHRDS proposal
;  12dec2014 tmb  modified for HRDS structure paper
;  27jan2017 tmb  modifile for SHRDS Pilot paper
;  18dec2018 tmb  using latest catalog from Wenger 
;  27apr2020 tmb  using latest TVW data set. tweaked for AS312 display 
;
on_error,!debug ? 0 : 2
compile_opt idl2
@CT_IN
;
; ==> BEWARE ! USING KEYWORDS THIS WAY PRECULUES PASSING
;              A PURE ZERO VALUE BECAUSE THAT SETS THE 
;              KEYWORD TO BE FALSE .... 
;
if KeyWord_Set(lmin) then print,'lmin',lmin
if KeyWord_Set(lmax) then print,'lmax',lmax 
if KeyWord_Set(bmin) then print,'bmin',bmin
if KeyWord_Set(bmax) then print,'bmax',bmax 
if KeyWord_Set(vmin) then print,'vmin',vmin
if KeyWord_Set(vmax) then print,'vmax',vmax 
;
if KeyWord_Set(help)  then begin & get_help,'lvplot' & return & endif

if KeyWord_Set(ps) and KeyWord_Set(fileps)  then begin 
   print,'ERROR: CANNOT use keywords PS and FILEPS simultaneously !!!'
   return & endif

if (~KeyWord_Set(lmin) and KeyWord_Set(lmax)) or (KeyWord_Set(lmin) and ~KeyWord_Set(lmax)) then begin 
   print,'ERROR: *MUST* use keywords LMIN and LMAX simultaneously !!!'
   return & endif

if (~KeyWord_Set(bmin) and KeyWord_Set(bmax)) or (KeyWord_Set(bmin) and ~KeyWord_Set(bmax)) then begin 
   print,'ERROR: *MUST* use keywords BMIN and BMAX simultaneously !!!'
   return & endif

if (~KeyWord_Set(vmin) and KeyWord_Set(vmax)) or (KeyWord_Set(vmin) and ~KeyWord_Set(vmax)) then begin 
   print,'ERROR: *MUST* use keywords VMIN and VMAX simultaneously !!!'
   return & endif

if KeyWord_Set(all) then begin 
   SetDefaultValue,arms,1 &   SetDefaultValue,ring,1
   SetDefaultValue,vt,1   &   SetDefaultValue,kpc3,1
endif
;
case 1 of
         KeyWord_Set(ps): printon
     KeyWord_Set(fileps): begin & printon,fileps & SetDefaultValue,ps,1 & end 
;                         Trick to set ps keyword if it isn't: David Fanning is God. 
                    else:
endcase
;
; Now plot WISE Catalog Sources
;
;fname='/home/bania/papers/structure/data/wise_hii_V1.3alpha_hrds.dat'
;fname='/home/bania/papers/structure/data/wise_hii_V1.3_hrds.dat'
; Wenger HII region list jan 2019
;fname='/home/bania/papers/structure/data/wenger_hii_list.dat'
fname='/mnt/drang/data/all_hii_lv.txt'
wise=' ' & read_table,fname,data=wise 
; find nebulae with Vlsr
idx=where(wise.vlsr gt -900.) ; -999. is nominal value
cat=wise[idx]
gl=cat.glong & gb=cat.glat & vlsr=cat.vlsr
num=n_elements(gl) & snum=fstring(num,'(i5)')
;
if ~KeyWord_Set(circle) then begin 
    idx=where(gl gt 180.) & gl[idx]=gl[idx]-360.  ;  switch to gl = +/- 180. degrees
 endif
;
; Now make plot
; (Glong,Vlsr) diagram for HII region catalog
;
;lmin=-180. & lmax=+180. & vmin=-150. & vmax=+150.
;lmin=-2. & lmax=+0. & vmin=-230. & vmax=-170.
;lmin=-0. & lmax=+30. & vmin=-150. & vmax=+150.
;
;vmin=-250. & vmax=+250.
;
if ~KeyWord_Set(lmin) then lmin=-180. & if ~KeyWord_Set(lmax) then lmax=+180.
if ~KeyWord_Set(bmin) then bmin= -90. & if ~KeyWord_Set(bmax) then bmax= +90.
if ~KeyWord_Set(vmin) then vmin=-150. & if ~KeyWord_Set(vmax) then vmax=+150.
;
;lmin=-180. & lmax=0.   ; hack to go forward for PilotPaper
;
; Now filter the data arrays according to KeyWord limits

;
ntick=(lmax-lmin)/10. + 1
ntick=ntick/3.
;
!p.multi=0 ; ******  single plot figure
syms,1,1,1 ; closed circle 
size=0.5
if KeyWord_Set(compare) then begin & size=1.5 & syms,4,1,0 & endif  ; open diamond
clr=!white
clr=!d.name eq 'PS' ? !black : !white  ; sets color for PostScript
;                                        and graphics Xterm correctly 
;  filter to plot only inside box
;idx=where(gl ge ymin and gl le ymax and gb ge bmin and gb le bmax and vlsr ge xmin and vlsr le xmax)
;idx=where(gl ge ymin and gl le ymax and vlsr ge xmin and vlsr le xmax)
idx=where(gl   ge lmin and gl   le lmax and $
          gb   ge bmin and gb   le bmax and $
          vlsr ge vmin and vlsr le vmax)
;
gl=gl[idx] & vlsr=vlsr[idx] 
nsample=n_elements(gl) & snsample=fstring(nsample,"(i5)")
sbmin=fstring(bmin,'(f6.1)') & sbmax=fstring(bmax,'(f6.1)')
sdeg=TeXtoIDL("^\circ")
sleq=TeXtoIDL(" \leq ")
;
if ~KeyWord_Set(label) then begin
   label=snsample+' Milky Way H II Regions: '
   brange=sbmin+sdeg+sleq+'Bgal'+sleq+sbmax+sdeg
   label=label+brange
;   subtitle=brange
   subtitle=' '
endif
;
kms=textoidl('km s^{-1}')
xlab='LSR Velocity'+' ('+kms+')'
ylab='Galactic Longitude (deg)'
plot,vlsr,gl,psym=8,xtitle=xlab,ytitle=ylab,title=label, $
subtitle=subtitle, $
yrange=[lmin,lmax],xrange=[vmin,vmax],/xstyle,ystyle=1, $
yticks=ntick, yminor=3.,color=clr, $
symsize=size,thick=1.5,charsize=2.0,charthick=3.0,xthick=2.0,ythick=2.0
;symsize=size*1.5,thick=1.5,charsize=2.0,charthick=2.0,xthick=2.0,ythick=2.0
;
;oplot,[-100.],[-120.],psym=8,color=!magenta
;
; show lgal 0 and 0 km/s LSR together with +/- 90 degree longitudes solid lines
; show GBT Lgal horizon at Bgal=0 deg  dashed lines
; Annotate the Galactic Quadrants
; Make sure lmin/lmax and vmin/vmax all for the annotation
;
xmin = !x.crange[0] & ymin=!y.crange[0]
xmax = !x.crange[1] & ymax=!y.crange[1]
if lmin lt 0. and lmax gt 0. then plots,xmin,0.0 & plots,xmax,0.0,/continue
plots,0.0,ymin & plots,0.0,ymax,/continue
plots,xmin,+90. & plots,xmax,+90.,/continue
plots,xmin,-90. & plots,xmax,-90.,/continue
;plots,xmin,+180. & plots,xmax,+180.,/continue
;
; GBT Lgal horizon at Bgal=0  Dec > -45 deg
if KeyWord_Set(oz) then begin
   plots,xmin,-20. & plots,xmax,-20.,/continue,linestyle=2
   plots,xmin,-100. & plots,xmax,-100.,/continue,linestyle=2
endif
; label Galactic quadrants
if KeyWord_Set(quads) then begin
 vel=vmin+20.
 xyouts,vel,100.,'II',alignment=0.5,charsize=3.0,charthick=2.0
 xyouts,vel,10.,'I',alignment=0.5,charsize=3.0,charthick=2.0
 xyouts,vel,-80.,'IV',alignment=0.5,charsize=3.0,charthick=2.0
 xyouts,vel,-170.,'III',alignment=0.5,charsize=3.0,charthick=2.0
endif
;
if KeyWord_Set(compare) then begin ; Paladini et al. catalog 
   fname='/data/hii/Survey.dat' 
   data=1.
   read_table,fname,data=data
;  Plot Paladini et al. 
   gl=data.l_gal & vlsr=data.Vlsr & flag=data.flag
   idx=where(gl gt 180.) & gl[idx]=gl[idx]-360.  ;  switch to gl = +/- 180. degrees
   idx=where(flag eq 0)  & gl=gl[idx] & vlsr=vlsr[idx] ; only Paladini et al. sources
;  filter to plot only inside box
   idx=where(gl ge ymin and gl le ymax and vel ge xmin and vel le xmax)
   gl=gl[idx] & vlsr=vel[idx] 
   syms,3,1,1  ; filled square
   plots,vel,gl,psym=8,symsize=1.,color=!orange
;  now pick out the GBT Discovery survey sources
   gl=data.l_gal & gb=data.b_gal & vel=data.vlsr 
   idx=where(gl gt 180.) & gl[idx]=gl[idx]-360.  ;  switch to gl = +/- 180. degrees
;  filter for GBT sources
   idx=where(flag eq 1)  & gl=gl[idx] & vel=vel[idx] 
;  filter to plot only inside box
   idx=where(gl ge ymin and gl le ymax and vel ge xmin and vel le xmax)
   gl=gl[idx] & vel=vel[idx] 
   syms,4,1,1   ; filled diamond
   plots,vel,gl,psym=8,symsize=1.5,color=!orange
endif
;
; Plot ATCA pilot survey sources 
;
;fname='/home/bania/papers/structure/data/atca.dat'
;fname='/home/bania/papers/structure/data/pilotSurvey.dat'
;atca=' ' & read_table,fname,data=atca
;gl=atca.wise_glong & gb=atca.wise_glat & vlsr=atca.vlsr
;known=atca.known 
;numATCA=n_elemements(atca)
numATCA=0
;
if ~KeyWord_Set(circle) then begin ;  switch to gl = +/- 180. degrees
    idx=where(gl gt 180.) & gl[idx]=gl[idx]-360.  
 endif
;
; default is to plot ATCA sources as normal 
;syms,1,1,1
;plots,vlsr,gl,psym=8,symsize=size*1.5, color=clr
;
; highlight the new ATCA sources
if KeyWord_Set(fatca) then begin
   for i=0,numATCA-1 do begin
      case known[i] of
         'y':begin
             syms,1,2,0           ; open big circle
             plots,vlsr[i],gl[i],psym=8,symsize=size*2.0,color=!magenta
             end
        else:begin
             syms,3,1,1           ; filled square
             plots,vlsr[i],gl[i],psym=8,symsize=size*2.0,color=!red
             end
      endcase   
   endfor
endif
;
; Annotations triggered by keywords: arms  vt  ring 
;
if keyword_Set(arms) then begin
;  Solid Body rotation: 25 km/s/kpc for 4.0 kpc length bar
   plots,-100.0,-28.0,thick=1.0,color=!red & plots,100.0,+28.0,thick=1.0,color=!red,/continue
 ;  Spiral Arms, well a circularly rotating ring from # vs Rgal
;  histogram peaks at Rgal = 4.25 and 6.00 kpc and Brandt rotation curve

plots, -64.9,-44.9 & plots, +64.9,+44.9,thick=1.0,/continue,color=!red
endif
;
if KeyWord_Set(bar) then  begin
plots,-107.4,-30.0 & plots,+107.4,+30.0,thick=1.,/continue,color=!red
;plots,-110.,-25.0 & plots,+110,+25.0,thick=2.,linestyle=2,/continue,color=!red
;   plots,-130.,-22.0 & plots,+130,+22.0,thick=2.,linestyle=2,/continue,color=!red
endif
;
if keyword_set(vt) then begin
;  Brand 1986 rotation curve terminal velocity locus
   clr=!magenta
   vtan,color=clr
endif
;
;
;  The Cohen and Davies Ring
if keyword_set(ring) then begin
   R0=10.0 & Theta0=250.0 & Rring=4.0 & Vrot=+210.0 & Vexp=+53.0
   Vrot=Vrot*(R0/Rring)
;
   i=0
   for theta=0.,360.,0.01 do begin
       thetaR=theta*!dtor
       y=Rring*sin(thetaR)
       x=R0 - Rring*cos(thetaR)
       GlongR=atan(y,x)
       Glong=GlongR*!radeg
       Vlsr=Vrot*sin(GlongR) - Vexp*cos(GlongR+thetaR) - Theta0*sin(GlongR)
       case i of
                0: plots,Vlsr,Glong
             else: if Glong ge ymin and Glong le ymax then begin
;                     plots,Vlsr,Glong,thick=1.0,color=!magenta,/continue 
;                      plots,Vlsr,Glong,thick=2.0,color=clr,/continue
                      plots,Vlsr,Glong,/continue
                   endif
       endcase
       i=i+1
   endfor
endif 
;
;  Near and Far 3 Kpc Arm Loci from Dame et al. (2008) ApJ
;  Near: Vlsr=-53.1+4.16*Lgal  Far: vlsr=+56.0+4.08*Lgal
;
if KeyWord_Set(kpc3) then begin
;glmin=-20.d & glmax=+20.d
glmin=-12.d & glmax=+12.d
vminNear=-53.1+4.16*glmin & vmaxNear=-53.1+4.16*glmax
vminFar =+56.0+4.08*glmin & vmaxFar =+56.0+4.08*glmax  
plots,vmaxNear,glmax & plots,vminNear,glmin,thick=1.0,/continue,color=!magenta
plots,vmaxFar, glmax & plots,vminFar, glmin,thick=1.0,/continue,color=!magenta
endif
;
if keyword_set(ps) then printoff
;
total=num+numATCA
print
print,'===>> Total Number of sources is = '+fstring(total,'(i6)')
print,num,numATCA
print
;
flush:
!p.multi=0
;
@CT_OUT
return
end
