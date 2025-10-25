pro necavity,size=size,strom=strom,center=center,pathlength=pathlength,$
           cygcenter=cygcenter,vary=vary,file=file,help=help,ps=ps
;+
; NAME: NECAVITY
;       
;        ===================================================================
;        Syntax:necavity,size=size,strom=strom,center=center,$
;                        pathlength=pathlength,cygcenter=cygcenter,$
;                        vary=vary,file=file,help=help,ps=ps
;        ===================================================================
;
;   necavity  calculate electon density in the cavity in Cyg OB2
;   -------- 
;
;
;   KEYWORDS:   strom - make calculation using S*, assuming Stromgren sphere
;                  em - make calculation using EM, from CGPS data
;           cygcenter - define the (gl,gb) center as ~ (80.22,0.78),
;                          the nominal center
;          pathlength - set the path length, in pc
;                file - print stars in cavity to file
;                vary - make a plot of ne for various path lengths  
;                help - gives this help
;                  ps - make a PostScript file (only for vary keyword)
;
;-
; MODIFICATION HISTORY:
;
; V8.0 12 July 2016 drr
;      13 July 2016 drr added keywords hi, h2, and whii
;      10 July 2017 drr added keyword log   
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'necavity' & return & endif 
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
if ~keyword_set(size) then size=12.
dist=1.37e+03 & theta=atan(size/dist) & theta=theta*!radeg
theta0=theta/2.
;
;   1. Use the relationship on pp138 of Physics of the interstellar medium
;          Mf/Ms=(Rf^3*nf)/(Rs^3)n0)=2Ti/Tn
;
;   2. Use free-free spectral luminosity relationship:
;          http://www.cv.nrao.edu/course/astr534/PDFnewfiles/FreeFreeEmission.pdf
;          (N_Ly/s^-1)=6.3*10^52*(T_e/10^4K)^-0.45*(nu/GHz)^0.1*(L_nu/10^20WHz^-1)
;   3. Use optical depth and emission measure relationship:
;          tau=3.28*10^-7*(T_e/10^4K)^-0.45*(nu/GHz)^-2.1*(EM/pccm^-6)
;
if ~keyword_set(center) then center=[80.15,1.05]
if keyword_set(cygcenter) then center=[80.224456,0.7842234] ; from Wright 2015
; Plot emission contours from CGPS 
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
;
; Use optical depth and emission measure relationship:
;    tau = 3.28*10^-7 * (T_e/10^4K)^-1.35 * (nu/GHz)^-2.1 * (EM/pccm^-6)
;
T_e=1e4 ; Typical HII region electron temperature in K
nu=1420e6 ; 1420 MHz frequency
a=3.28e-7 ; constant in optical depth equation
; Define b to be all of the terms multiplying EM in the right hand
;    side of the equation:
b = a * (T_e/(1e4))^(-1.35) * (nu/1e9)^(-2.1)
;
; Calculate tau: 
;      Each region (reg1,reg2,reg3,reg4) is an array of values of T_b.
;      First, make sure all of the values are numbers
nan1=where(~finite(reg1)) & reg1[nan1]=0
nan2=where(~finite(reg2)) & reg2[nan2]=0
nan3=where(~finite(reg3)) & reg3[nan3]=0
nan4=where(~finite(reg4)) & reg4[nan4]=0
;      Then, using the optically thin limit (e.g. T_b=T_e*tau), tau=T_b/T_e
tau1=reg1/T_e
tau2=reg2/T_e
tau3=reg3/T_e
tau4=reg4/T_e
;
; Now divide tau by b. This will isolate EM 
EM1=tau1/b
EM2=tau2/b
EM3=tau3/b
EM4=tau4/b
;
;
allEM=[EM1[where(EM1 gt 0)],EM2[where(EM2 gt 0)],$
       EM3[where(EM3 gt 0)],EM4[where(EM4 gt 0)]]
;
; Now use the definition of EM to solve for n_e:
;      EM=Integral(n_e^2 ds) = n_e^2 * L,  where L is the path length
;                                           through the nebula 
;
dist=1.37e+03
deltadist=0.055e+03
theta=0.0092409652 ; calulated using ra and dec-- NOT gl,gb
theta=.013611
theta=theta/!radeg   ; angle in radians
pxsz=dist*tan(theta) ; width of an individual pixel in pc
deltapxsz=deltadist*tan(theta)
;
L=pxsz
if keyword_set(pathlength) then L = pathlength
deltaL=deltapxsz
if keyword_set(pathlength) then deltaL = pathlength*deltadist
n_e1=sqrt(EM1/L)
n_e2=sqrt(EM2/L)
n_e3=sqrt(EM3/L)
n_e4=sqrt(EM4/L)
delta_n_e1=sqrt((0.5*sqrt((EM1/(L^3)*deltaL)))^2)
delta_n_e2=sqrt((0.5*sqrt((EM2/(L^3)*deltaL)))^2)
delta_n_e3=sqrt((0.5*sqrt((EM3/(L^3)*deltaL)))^2)
delta_n_e4=sqrt((0.5*sqrt((EM4/(L^3)*deltaL)))^2)
;
;
all=[n_e1[where(n_e1 gt 0)],n_e2[where(n_e2 gt 0)],$
       n_e3[where(n_e3 gt 0)],n_e4[where(n_e4 gt 0)]]
;
;
mx=max(all)
mn=min(all[where(all gt 0)])
;
allerrors=[delta_n_e1,delta_n_e2,delta_n_e3,delta_n_e4]
mxerror=max(allerrors)
mn=min(allerrors[where(allerrors gt 0)])
;
;
; Find the density in the circled region
circxmin=center[0]-theta0 & circxmax=center[0]+theta0
circymin=center[1]-theta0 & circymax=center[1]+theta0
l1circidx=where(l1 lt circxmax and l1 gt circxmin)
b1circidx=where(b1 lt circymax and b1 gt circymin)
l2circidx=where(l2 lt circxmax and l2 gt circxmin)
b2circidx=where(b2 lt circymax and b2 gt circymin)
l3circidx=where(l3 lt circxmax and l3 gt circxmin)
b3circidx=where(b3 lt circymax and b3 gt circymin)
l4circidx=where(l4 lt circxmax and l4 gt circxmin)
b4circidx=where(b4 lt circymax and b4 gt circymin)
;
n_e1circ=n_e1[min(l1circidx):max(l1circidx),min(b1circidx):max(b1circidx)]
l1circ=l1[l1circidx] & b1circ=b1[b1circidx]
n_e2circ=n_e2[min(l2circidx):max(l2circidx),min(b2circidx):max(b2circidx)]
l2circ=l2[l2circidx] & b2circ=b2[b2circidx]
n_e3circ=n_e3[min(l3circidx):max(l3circidx),min(b3circidx):max(b3circidx)]
l3circ=l3[l3circidx] & b3circ=b3[b3circidx]
n_e4circ=n_e4[min(l4circidx):max(l4circidx),min(b4circidx):max(b4circidx)]
l4circ=l4[l4circidx] & b4circ=b4[b4circidx]
;
;
dn_e1circ=delta_n_e1[min(l1circidx):max(l1circidx),$
                     min(b1circidx):max(b1circidx)]
dn_e2circ=delta_n_e2[min(l2circidx):max(l2circidx),$
                     min(b2circidx):max(b2circidx)]
dn_e3circ=delta_n_e3[min(l3circidx):max(l3circidx),$
                     min(b3circidx):max(b3circidx)]
dn_e4circ=delta_n_e4[min(l4circidx):max(l4circidx),$
                     min(b4circidx):max(b4circidx)]
;
;
lo=min([min(n_e1),min(n_e2),min(n_e3),min(n_e4)])
hi=max([max(n_e1),max(n_e2),max(n_e3),max(n_e4)])
;
dist=1.37e+03 & theta=atan(size/dist) & theta=theta*!radeg
;tvcircle,theta/2.0,center[0],center[1],!green,/data,thick=8
;
circ1=make_array(n_elements(l1circ),n_elements(b1circ))
circ1errors=make_array(n_elements(l1circ),n_elements(b1circ))
for p=0,n_elements(l1circ)-1 do begin
   for r=0,n_elements(b1circ)-1 do begin
      if sqrt((l1circ[p]-center[0])^2 + (b1circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ1[p,r]=n_e1circ[p,r]
         circ1errors[p,r]=dn_e1circ[p,r]
      endif
   endfor
endfor
;
circ2=make_array(n_elements(l2circ),n_elements(b2circ))
circ2errors=make_array(n_elements(l2circ),n_elements(b2circ))
for p=0,n_elements(l2circ)-1 do begin
   for r=0,n_elements(b2circ)-1 do begin
      if sqrt((l2circ[p]-center[0])^2 + (b2circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ2[p,r]=n_e2circ[p,r]
         circ2errors[p,r]=dn_e2circ[p,r]
      endif
   endfor
endfor
;
circ3=make_array(n_elements(l3circ),n_elements(b3circ))
circ3errors=make_array(n_elements(l3circ),n_elements(b3circ))
for p=0,n_elements(l3circ)-1 do begin
   for r=0,n_elements(b3circ)-1 do begin
      if sqrt((l3circ[p]-center[0])^2 + (b3circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ3[p,r]=n_e3circ[p,r]
         circ3errors[p,r]=dn_e3circ[p,r]
      endif
   endfor
endfor
;
circ4=make_array(n_elements(l4circ),n_elements(b4circ))
circ4errors=make_array(n_elements(l4circ),n_elements(b4circ))
for p=0,n_elements(l4circ)-1 do begin
   for r=0,n_elements(b4circ)-1 do begin
      if sqrt((l4circ[p]-center[0])^2 + (b4circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ4[p,r]=n_e4circ[p,r]
         circ4errors=dn_e4circ[p,r]
      endif
   endfor
endfor
;
;
emne=[]
demne=[]
;
if n_elements(l1circidx) gt 1 and n_elements(b1circidx) gt 1 then begin
   emne=[emne,avg(circ1[where(circ1 gt 0)])]
   demne=[demne,avg(circ1errors[where(circ1 gt 0)])]
endif
;
if n_elements(l2circidx) gt 1 and n_elements(b2circidx) gt 1 then begin
   emne=[emne,avg(circ2[where(circ2 gt 0)])]
   demne=[demne,avg(circ2errors[where(circ2 gt 0)])]
endif
;
if n_elements(l3circidx) gt 1 and n_elements(b3circidx) gt 1 then begin
   emne=[emne,avg(circ3[where(circ3 gt 0)])]
   demne=[demne,avg(circ3errors[where(circ3 gt 0)])]
endif
;
if n_elements(l4circidx) gt 1 and n_elements(b4circidx) gt 1 then begin
   emne=[emne,avg(circ4[where(circ4 gt 0)])]
   demne=[demne,avg(circ4errors[where(circ4 gt 0)])]
endif
;
;
emne  = avg(emne)
demne = avg(demne)
upperemne = emne + demne
loweremne = emne - demne
;
;
;
;
; Read stars from Wright et al 2015 in MT91
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' '
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongw, glatw, 1
syms,1,1,1
;
;
; Determine which stars are in the circle
centerl=center[0] & centerb=center[1]
dr=sqrt((glongw-centerl)^2+(glatw-centerb)^2)
if ~keyword_set(size) then size=12.
dist=1.37e+03 & theta=atan(size/dist) & theta=theta*!radeg
incircle=where(dr lt theta/2.)
ncircle=n_elements(incircle)
inmt91w=mt91w[incircle]
insptype=sptype[incircle]
insptype=strtrim(insptype,2)
if keyword_set(file) then begin
   fname='/home/danryb/Cygnus/data/ne/StarsInCavity.dat'
   openw,unit,fname,/get_lun
   fmt='(i3,3x,a5,3x,f7.3)'
   printf,unit,"MT91","SpType","Mass",format='(a4,2x,a6,2x,a4)'
   printf,unit,"ID","Type","M_Sun",format='(a2,2x,a4,4x,a5)'
   for i=0,ncircle-1 do begin
      printf,unit,inmt91w[i],insptype[i],inmasses[i],format=fmt
   endfor
   free_lun,unit
endif
                                ;
types=['O3If+O6V','O3If','O5III','O5I+O3.5III','O5If+B0V','O5.5V',$
       'O6V','O6I+O5.5III','O6.5III','O7V','O7V+O9V','O7III','O7.5V',$	
       'O7.5III','O8V','O8.5V','O8.5I','O9V+B6V','O9V','O9V+B9V','O9III',$
       'O9I','O9.5V','O9.5V+B0V','O9.5I','B0V','B0V+B3V','B0V+B2V',$	
       'B0III','B0Iab','B0.5V','B0.5V+B2.5V','B0.5V+B1.5V','B1V','B1V+B2V',$
       'B1III','B1I','B1Ib','B1.5V','B1.5III','B1.5III+B1V','B2Ve','B2V',$
       'B2V+B3V','B2III','B2II','B2.5V','B3V','B3IV','B3III','B3I','B3.5Ia+',$
       'B4V','B4III','B5V','B5IV','WC4','WN7o/CE+O7V((f))','WC6+O8III',$
       'O6IV+O9III','O6.5III','O7I+O6I+O9V','O7I','O7I+O9I','O8III+O8III',$	
       'O8II','O9.5V','B0.2V','B0Ia','B0Ib+B0III','B0Ib','B0.5III','B0.7Ib']
;
;
; Create array that, for each spectral type, contains QH, QHe, qH, qHe
;    See Ionizing Photon Emission Rates from O- and
;    Early B-Type Stars and Clusters
;    by Sternberg, Hoffman, & Pauldrach
;    Also, Properties of Wolf-Rayet Stars (ARAA) by Paul A. Crowther
QHQHeqHqHe=[$
           ;V
           49.87, 49.29,  24.84,   24.26,$    ;O3V
           49.68, 49.06,  24.72,   24.09,$    ;O4V
           49.59, 48.94,  24.66,   24.01,$    ;O4.5V
           49.49, 48.83,  24.59,   23.93,$    ;O5V
           49.39, 48.70,  24.52,   23.83,$    ;O5.5V
           49.29, 48.56,  24.45,   23.72,$    ;O6V
           49.18, 48.46,  24.37,   23.65,$    ;O6.5V
           49.06, 48.32,  24.28,   23.53,$    ;O7V
           48.92, 48.11,  24.17,   23.36,$    ;O7.5V
           48.75, 47.86,  24.03,   23.14,$    ;O8V
           48.61, 47.55,  23.92,   22.85,$    ;O8.5V
           48.47, 47.17,  23.80,   22.50,$    ;O9V
           48.26, 46.63,  23.62,   21.99,$    ;O9.5V
           48.02, 45.82,  23.40,   21.20,$    ;B0V
           47.71, 45.36,  23.12,   20.77,$    ;B0.5V
           ;III
           49.98, 49.42,  24.83,   24.27,$    ;O3III
           49.86, 49.23,  24.71,   24.08,$    ;O4III
           49.78, 49.11,  24.64,   23.97,$    ;O4.5III
           49.72, 49.01,  24.58,   23.88,$    ;O5III
           49.64, 48.90,  24.51,   23.77,$    ;O5.5III
           49.56, 48.81,  24.43,   23.69,$    ;O6III
           49.46, 48.64,  24.33,   23.52,$    ;O6.5III
           49.36, 48.50,  24.24,   23.38,$    ;O7III
           49.12, 48.09,  24.00,   22.98,$    ;O8III
           49.01, 47.87,  23.89,   22.75,$    ;O8.5III
           48.86, 47.47,  23.74,   22.35,$    ;O9III
           48.67, 46.81,  23.55,   21.69,$    ;O9.5III
           48.39, 46.24,  23.27,   21.12,$    ;B0III
           48.06, 45.66,  22.93,   20.54,$    ;B0.5III
           ;I
           50.10, 49.53,  24.82,   24.25,$    ;O3I
           50.02, 49.34,  24.70,   24.02,$    ;O4I
           49.98, 49.29,  24.63,   23.94,$    ;O4.5I
           49.93, 49.17,  24.56,   23.80,$    ;O5I
           49.87, 49.06,  24.48,   23.67,$    ;O5.5I
           49.82, 48.98,  24.41,   23.57,$    ;O6I
           49.75, 48.86,  24.31,   23.42,$    ;O6.5I
           49.57, 48.56,  24.08,   23.08,$    ;O7.5I
           49.50, 48.42,  23.99,   22.91,$    ;O8I
           49.37, 48.14,  23.84,   22.60,$    ;O8.5I
           49.24, 47.73,  23.68,   22.17,$    ;O9I
           49.04, 46.94,  23.44,   21.35,$    ;O9.5I
           ;Wolf-Rayet Stars
           49.40, -999,   -999,    -999, $    ;WN7
           49.40, -999,   -999.    -999, $    ;WC4
           48.90, -999,   -999,    -999, $    ;WC6  
           ;Binary companions
           50.16, -999,   -999,    -999, $    ;O3If+06V
           50.20, -999,   -999,    -999, $    ;O5I+O3.5III           
           50.04, -999,   -999,    -999, $    ;O6I+O5.5III
           49.16, -999,   -999,    -999, $    ;O7V+O9V
           48.46, -999,   -999,    -999, $    ;O9.5+B0V
           49.56, -999,   -999,    -999, $    ;WN7+O7V
           49.32, -999,   -999,    -999, $    ;WC6+O8III
           49.43, -999,   -999,    -999, $    ;O6IV+O9III
           50.03, -999,   -999,    -999, $    ;O7I+O6I+O9V
           49.74, -999,   -999,    -999, $    ;O7I+O9I
           49.42, -999,   -999,    -999, $    ;O9III+O8III
           ;Later B stars
           0,        0,      0,       0]   
;        
;
;
; Now create an array that stores the indeces of the QHQHeqHqHe
;  values for each star in types
indexes=[44,29,18,45,32,4,$
         5,46,21,7,47,22,8,$
         22,9,10,38,11,11,11,25,$
         39,12,48,40,13,13,13,$
         27,40,14,14,14,14,14,$
         28,40,40,14,28,28,14,14,$
         14,28,28,14,14,14,28,40,40,$
         55,55,55,55,42,49,50,$
         51,21,52,35,53,54,$
         37,12,14,40,40,40,40,28,40]
;
;
bigQHtotal=[] & bigQHetotal=[]
littleqHtotal=[] & littleqHetotal=[]
;   
;  
lowerbigQHtotal=[] & lowerbigQHetotal=[]
lowerlittleqHtotal=[] & lowerlittleqHetotal=[]
;
upperbigQHtotal=[] & upperbigQHetotal=[]
upperlittleqHtotal=[] & upperlittleqHetotal=[]
;
;
;
for i=0,ncircle-1 do begin
   x=where(types eq insptype[i])
   print,x
   index=indexes[x] & index=4*index
   
   if index/4. eq 14 or index/4. eq 28 or index/4. eq 40 $
      or index/4. eq 43 or index/4. eq 55 then begin
      lowerindex = index
   endif else begin
      lowerindex = indexes[x]+1 & lowerindex=4*lowerindex
   endelse
   
   if index/4. eq 15 or index/4. eq 29 or index/4. eq 41 $
      or index/4. eq 44 then begin
      upperindex = index
   endif else begin
      upperindex = indexes[x]-1 & upperindex=4*upperindex
   endelse
   
   
   
   bigQHtotal=[bigQHtotal,QHQHeqHqHe[index]]
   bigQHetotal=[bigQHetotal,QHQHeqHqHe[index+1]]
   littleQHtotal=[littleQHtotal,QHQHeqHqHe[index+2]]
   littleQHetotal=[littleQHetotal,QHQHeqHqHe[index+3]]
   
   lowerbigQHtotal=[lowerbigQHtotal,QHQHeqHqHe[lowerindex]]
   lowerbigQHetotal=[lowerbigQHetotal,QHQHeqHqHe[lowerindex+1]]
   lowerlittleQHtotal=[lowerlittleQHtotal,QHQHeqHqHe[lowerindex+2]]
   lowerlittleQHetotal=[lowerlittleQHetotal,QHQHeqHqHe[lowerindex+3]]
   
   upperbigQHtotal=[upperbigQHtotal,QHQHeqHqHe[upperindex]]
   upperbigQHetotal=[upperbigQHetotal,QHQHeqHqHe[upperindex+1]]
   upperlittleQHtotal=[upperlittleQHtotal,QHQHeqHqHe[upperindex+2]]
   upperlittleQHetotal=[upperlittleQHetotal,QHQHeqHqHe[upperindex+3]]
endfor
;
;   
bigQHtotal=bigQHtotal[where(bigQHtotal gt 0)]
lowerbigQHtotal=lowerbigQHtotal[where(lowerbigQHtotal gt 0)]
upperbigQHtotal=upperbigQHtotal[where(upperbigQHtotal gt 0)]
;
;
; IDL can't handle numbers this big, so factor out 10^47 and use log
;    properties to calculate the rest
addpower=bigQHtotal-47 & addpower=10^addpower
totalQh=47+alog10(total(addpower)) ; log(total number of ionizing photons/s)
;
loweraddpower=lowerbigQHtotal-47
loweraddpower=10^loweraddpower
lowertotalQh=47+alog10(total(loweraddpower))

upperaddpower=upperbigQHtotal-47
upperaddpower=10^upperaddpower
uppertotalQh=47+alog10(total(upperaddpower))

Qherror=avg([avg(totalQh-lowertotalQh),avg(uppertotalQh-totalQh)])




; Calculate the electron density assuming a Stromgren sphere
;   with S*=total ionizing flux in the region
c1=(3./(4.*!pi))^(1./2.)         ; (3/4pi)^1/2
n=10.^(totalQh/2.)               ; S*^1/2
r=(size*3.085677e18)^(-3./2.)    ; R^-3/2
c2=(1e-13)^(-1./2.)              ; alpha^-1/2
stromne=c1*c2*n*r
;
lowern=10.^(lowertotalQh/2.)
lowerstromne=c1*c2*lowern*r
;
uppern=10.^(uppertotalQh/2.)
upperstromne=c1*c2*uppern*r
;
;
;
;
;
; Now print out all of the relavant data
starfmt='(a9,1x,i3,1x,a15,1x,f6.2,1x,a9)'
print,"There are",ncircle,"stars in the",size,"pc cavity",$
      format=starfmt
print,''
;
;
fmt='(a18,2x,f6.2,2x,a1,4x,f6.2,4x,1a,4x,f6.2)'
print,'    Method       |    ne    |  lower bound | upper bound '
print,'========================================================='
print,'Stromgren Sphere |',stromne,'|',$
      lowerstromne,'|',upperstromne,format=fmt
print,'                 |          |              |              '
print,'Emission Measure |',emne,'|',$
      loweremne,'|',upperemne,format=fmt
print,'                 |          |              |              '
;
;
if keyword_set(vary) then begin
   Ls     = findgen(100)*0.1+0.1
   plotne = emne * sqrt(L/Ls)
;
   xtitle = "Path Length (pc)"
   ytitle = textoidl('n_e (cm^{-3})')
   plot,Ls,plotne,xtitle=xtitle,ytitle=ytitle,thick=2.0,$
        charthick=2.5,charsize=2.5
   labelcolor=!white
   if keyword_set(ps) then labelcolor=!black
   flag,L,/no_value,color=labelcolor
   flag,9.0,/no_value,color=labelcolor
   hline,emne,/no_value,color=labelcolor
   hline,30.52,/no_value,color=labelcolor
endif
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
