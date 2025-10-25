pro labcont,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,cygx=cygx,box=box,cob2=cob2,$
             help=help,ps=ps
;+
; NAME: LABCONT
;       
;        ==================================================================
;        Syntax:labcont,glong=glong,glat=glat,cygx=cygx,box=box,cob2=cob2,$
;                help=help,ps=ps
;        ==================================================================
;
;   labcont  HI LAB survey full sky ananlysis: produces an l-b map of 
;   -------  HI for the entire sky. Keywords xmin, xmax, ymin, and
;            ymax may be used to narrow the range of the plot. A plot
;            of just Cygnus X can be produced using keyword cygx
;
;
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees 
;              xmax - maximum desired Galactic Longitude in degrees                
;              ymin - minimum desired Galactic Latitude in degrees
;              ymax - maximum desired Galactic Latitude in degrees
;              cygx - plot just the Cygnus X region (the same gl and
;                     gb used in the CfA 1.2m mini CO data)
;              box  - draw a box around the Cygnus X region (the same gl and
;                     gb used in the CfA 1.2m mini CO data)
;              cob2 - plot only Cyg OB2 range, with Cyg OB2 stars
;                        and WISE HII regions
;              help - gives this help
;              ps   - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 21 June 2016 drr
;      23 June 2016 drr added keywords xmin,xmax,ymin,ymax
;      28 June 2016 drr added cob2 keyword
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'labcont' & return & endif 
;
if Keyword_Set(ps) then printon
;
oldcursor=!cursor
!cursor=-1        ; turn off cursor 
!deja_vu=0
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
oldplthdr=!plthdr
;
fname='/data/hi/lab/lab.fit'
lab=mrdfits(fname,0,hdr,status=status,/silent)
; 
hdroff
;
; define longitude, latitude, and velocity arrays
;
gl0=1.800e2 & d_gl=-5.000e-1 & gl=findgen(721) & gl=gl0+gl*d_gl
gb0=-9.000e1 & d_gb=5.000e-1 & gb=findgen(361) & gb=gb0+gb*d_gb
vlsr0=-4.586045262155e5 & d_vlsr=1.030571969000e3 & vlsr=findgen(891) 
vlsr=vlsr0+vlsr*d_vlsr
;
; take care of scaling for each pixel (bzero and bscale given in
; header)
;
b0=7.000e1 & bscale=2.500e-3
;
if ~ keyword_set(xmin) then begin & xmin=-180.   & endif
if ~ keyword_set(xmax) then begin & xmax=180. & endif 
if ~ keyword_set(ymin) then begin & ymin=-90.   & endif
if ~ keyword_set(ymax) then begin & ymax=90. & endif 
if keyword_set(cygx) then begin
    xmin=73.875 & xmax=86.750 & ymin=-4.000 & ymax=5.000
 endif
;
; Read in Cyg OB2 star data to set range if keyword cob2 is set
;
if keyword_set(cob2) then begin
    fname='/home/danryb/Cygnus/data/cygnusOB2.dat' & data=' '
    read_table, fname, data=data, /silent
    rah = data.rah & ram = data.ram & ras = data.ras
    decd = data.decd & decm = data.decm & decs = data.decs
    sptype = data.sptype
    num = n_elements(rah)
    ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
    glong = fltarr(num) & glat = fltarr(num)
    glactc, ra, dec, 2000., glong, glat, 1
    xmin=79.5  & xmax=81.0
    ymin=-1d-8 & ymax=1.5 
 endif
;
; take care of longitude (x) and latitude (y) ranges
;
gl_idx=where(gl ge xmin and gl le xmax) & gl=gl[gl_idx]
gb_idx=where(gb ge ymin and gb le ymax) & gb=gb[gb_idx]
;
xmn=min(gl_idx) & ymn=min(gb_idx)
;
xrange=n_elements(gl)
yrange=n_elements(gb)
;
arr=make_array(xrange,yrange)
;
for i=0,xrange-1 do begin ; longitude loop
    for j=0,yrange-1 do begin ; latitude loop
        spect=lab[xmn+i,ymn+j,*]
        idx=where(spect eq -32768, count)
        spect=spect*bscale+b0
        if count ne 0 then spect[idx]=0 ; don't plot blanks
        whi=total(spect)
        whi=whi*d_vlsr
        arr[i,j]=whi
    endfor  ; end latitude loop
endfor  ; end longitude loop      
;
; Format contour color and spacing for default plot
;
lines=200 & spacing=65.5 
levels=18. +findgen(lines)*spacing
colors=fltarr(lines)
colors[0:1]=!blue & colors[2:6]=!cyan & colors[7:20]=!green
colors[21:29]=!yellow & colors[30:59]=!orange
colors[60:100]=!red & colors[101:199]=!black
if keyword_set(cygx) or keyword_set(cob2) then begin
;
; Make plot look pretty for Cygnus X
;
   colors[20:32]=!blue & colors[33:49]=!green & colors[50:79]=!yellow
   colors[80:99]=!orange & colors[101:199]=!red
endif
;
xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
title='Leiden/Argentine/Bonn (LAB) Integrated HI Emission Contour'
;
; Make black and white gradient for Cyg OB2
;
fill=0; default no fill, but fill for Cyg OB2
; Toggle fill and make plot a white and black gradient for Cyg OB2
if keyword_set(cob2) then begin & colors=(findgen(lines)-70)*5 & fill=1 & endif
;if keyword_set(cob2) then begin & colors=reverse((findgen(lines)-85)*5) & fill=1 & endif
;
contour,arr,gl,gb,levels=levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
  yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,title=title,charsize=2.5,$
  charthick=2.5,xthick=2.5,ythick=2.5,c_colors=colors,fill=fill
;
; draw a box around Cyg X if box keyword is set
if keyword_set(box) and ~keyword_set(cygx) then begin
    x0=72.875 & x1=86.750 & y0=-4.000 & y1=5.000
    plots,x0,y0 & plots,x0,y1,/continue,thick=2.5
    plots,x0,y1 & plots,x1,y1,/continue,thick=2.5
    plots,x1,y1 & plots,x1,y0,/continue,thick=2.5
    plots,x1,y0 & plots,x0,y0,/continue,thick=2.5
endif
;
if keyword_set(cob2) then begin
    ;
    ; Plot Cyg OB2 stars (read above)
    ;
    sort=['W*','D', 'A', 'N','O3*','O4*','O5*','O6*','O7*','O8*','O9*','I',$
          'B0*','E','L','R','B1*','Y','B','A','B2*','B3*','B4*','B5*']
    ;
    for i=0,5 do begin
       case i of 
       0: begin & type='W'        & end
       1: begin & type='O3 to O6' & end
       2: begin & type='O7 to O9' & end
       3: begin & type='B1'       & end
       4: begin & type='B2'       & end
       5: begin & type='B3 to B5' & end
       else: begin & end
       endcase
       w=where(strmatch(sptype,sort[4*i]) or strmatch(sptype,sort[4*i+1]) $
               or strmatch(sptype,sort[4*i+2]) or strmatch(sptype,sort[4*i+3]))
       clr=!red
       syms,1,1,1
       oplot,glong[w],glat[w],color=clr,psym=8
    endfor
    ;
    ; Read and plot WISE HII regions on contour
    ; 
    fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
    read_table, fname, data=data, /silent
    glong=data.glong
    glat=data.glat
    valid=where(data.vlsr gt -900.) & glong=glong[valid] & glat=glat[valid]
    neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
    ;
    syms, 1, 1, 1
    cyg=where(glong gt xmin and glong lt xmax and glat gt ymin and glat lt ymax)
    oplot, glong[cyg], glat[cyg], psym=8, color=!blue
    ;
 endif

if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
