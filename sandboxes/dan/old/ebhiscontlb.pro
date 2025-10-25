pro ebhiscontlb,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,cob2=cob2,help=help,ps=ps
;+
; NAME: EBHISCONTLB
;       
;        =============================================================
;        Syntax: ebhiscontlb,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                            cob2=cob2,help=help,ps=ps
;        =============================================================
;
;   ebhiscontlb  HI EBHIS full sky ananlysis: produces an l-b map of 
;   -----------  HI for approximately a 20x20 degree region of sky
;                centered at ra=310 deg, dec=40 deg, thus covering the
;                Cygnus X region, centered near Cyg OB2
;
;
;  
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees 
;              xmax - maximum desired Galactic Longitude in degrees                
;              ymin - minimum desired Galactic Latitude in degrees
;              ymax - maximum desired Galactic Latitude in degrees
;              cob2 - plot only the Cyg OB2 range, with Cyg OB2 stars
;                        and WISE HII regions
;              help - gives this help
;              ps   - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 28 June 2016 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'ebhiscontlb' & return & endif 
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
fname='/data/hi/ebhis/CAR_C16.fit'
ebhis=mrdfits(fname,0,hdr,status=status,/silent)
; 
; Define RA, DEC, and velocity arrays
;
ra0=310. & dra=.0542733333333333 & ra=findgen(407)-202.5 & ra=reverse(ra) & ra=ra*dra+ra0
dec0=29.0 & ddec=.0542733333333333 & dec=findgen(407) & dec=dec0+dec*ddec
v=findgen(945) & v=v-741.921630003202 & dv=1288.21496912415 & v=v*dv
;
; Set up glong and glat arrays for plotting; the sizes correspond to
; the number of pixels in the Cyg X range
;
glong=findgen(139)*.1 + 72.875
glat=findgen(90)*.1 - 4.000
;
; Create an array with four columns where the columns are RA index,
; DEC index, GL index, and GB index, respectively.
; Calculate GL and GB indices using a least distance calculation with
; respect to the glong and glat arrays (above)
;
arr=make_array(4,56090) ; There are 56090 columns because that is the number of 
                        ; points in the Cyg X range
count=0
for i=0,406 do begin ; for every RA
    for j=0,406 do begin ; for every DEC
        euler,ra[i],dec[j],gl,gb,select=1 ; convert RA and DEC to GL and GB
        ; save values in desired (GL,GB) range
        if (gl ge 72.875 and gl le 86.750 and gb ge -4.000 and gb le 5.000) then begin
         arr[0,count]=i ; store RA index
         arr[1,count]=j ; store DEC index
         glpt=min(where(abs(glong - gl) eq min(abs(glong - gl)))) ; find GL index
         gbpt=min(where(abs(glat - gb) eq min(abs(glat - gb)))) ; find GB index
         arr[2,count]=glpt ; store GL index
         arr[3,count]=gbpt ; store GB index
         count=count+1
      endif
   endfor
 endfor
;
; Extract the corresponding indices from the array and calculate the
; integrated HI intensity, storing the value in the array WHI
;
whi=make_array(139,90) ; (GL,GB)
for i=0,56089 do begin
    int=ebhis[arr[0,i],arr[1,i],*] ; Use RA and DEC indices to get intensity at point
    int=total(int) ; Integrate
    whi[arr[2,i],arr[3,i]]=int ; Store intensity to corresponding (GL,GB) point
 endfor
;
; Make a contour plot
;
lines=60 & spacing=120
levels=findgen(lines)*spacing -30
colors=fltarr(lines)
colors[0:5]=!purple & colors[5:12]=!blue & colors[13:20]=!green
colors[21:29]=!yellow & colors[30:39]=!orange & colors[40:59]=!red
;
xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
title='EBHIS Integrated HI Emission Contour'
;
if ~keyword_set(xmin) then begin & xmin=min(glong) & endif
if ~keyword_set(xmax) then begin & xmax=max(glong) & endif
if ~keyword_set(ymin) then begin & ymin=min(glat)  & endif
if ~keyword_set(ymax) then begin & ymax=max(glat)  & endif
;
fill=0
;
; Adjust range for Cyg OB2, and plot a black and white gradient
;
if keyword_set(cob2) then begin
;    colors=findgen(lines)*10+min(whi)
    colors=(findgen(lines)-20)*7
    fill=1 
    xmin=79.5 & xmax=81.0 & ymin=-1d-8 & ymax=1.5
endif
;
contour,whi,glong,glat,levels=levels,c_colors=colors,xtitle=xlab,ytitle=ylab,$
   title=title,/xstyle,/ystyle,charsize=2.5,charthick=2.5,xthick=2.5,ythick=2.5,$
   xrange=[xmax,xmin],yrange=[ymin,ymax],fill=fill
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
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
