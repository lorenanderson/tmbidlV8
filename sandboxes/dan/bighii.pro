pro bighii,stars=stars,hii=hii,radius=radius,$
           xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
           circle=circle,necalc=necalc,strom=strom,$
           center=center,xticks=xticks,$
           cygx=cygx,cgps=cgps,cygcenter=cygcenter,$
           plane=plane,symsize=symsize,reverse=reverse,$
           xray=xray,title=title,help=help,ps=ps
;+
; NAME: BIGHII
;       
;        ===================================================================
;        Syntax:  bighii,stars=stars,hii=hii,radius=radius,$          
;                        xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$    
;                        circle=circle,necalc=necalc,strom=strom,$    
;                        center=center,xticks=xticks,$      
;                        cygx=cygx,cgps=cgps,cygcenter=cygcenter,$    
;                        plane=plane,symsize=symsize,reverse=reverse,$
;                        xray=xray,title=title,help=help,ps=ps     
;        ===================================================================
;
;   bighii    Plot and make calculations for Cyg X as a massive HII region
;   ------
;
;
;   KEYWORDS:
;               stars - plot stars on the contour
;                 hii - plot HII regions
;              radius - the radius of the HII region (default is 
;                       80 pc, assuming 1.37 kpc distance)
;                xmin - minimum Galactic Longitude
;                xmax - maximum Galactic Longitude
;                ymin - minimum Galactic Latitude
;                ymax - maximum Galactic Latitude
;              circle - draw the cavity circle
;              necalc - calculate the electron density
;               strom - calculate the electron density, assuming
;                         that everything within radius is part of
;                         large Stromgren sphere
;              center - define the (gl,gb) center of the cavity.
;                          Default is (80.15,1.05)
;              xticks - same as default keyword for PLOT procedure           
;                cygx - set Cygnus X as the viewing window
;           cygcenter - give and X showing the center of Cyg OB2  
;               plane - show the the plane of the Galaxy
;                         for l in [55,130] and b in [-3.5,5.5]  
;               title - title to give the plot
;             reverse - plot the reverse colors (dark = more intense)
;                xray - show the X-ray sources that are probable SNes
;                help - gives this help
;                  ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 Apr 06 2018 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'bighii' & return & endif 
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
if ~keyword_set(xmax) then xmax = 90
if ~keyword_set(xmin) then xmin = 70
if ~keyword_set(ymax) then ymax = 5
if ~keyword_set(ymin) then ymin = -3

if keyword_set(cygx) then begin
   xmin=72.875 & xmax=86.750
   ymin=-4 & ymax=5
endif

if keyword_set(plane) then begin
   xmin = 55 & xmax = 130;195
   ymin = -3.5 & ymax = 5.5
endif
if ~keyword_set(title) then title=''
;
syms,1,1,1
if keyword_set(plane) then syms,1,.25,1
if keyword_set(symsize) then syms,1,symsize,1
;
; Set the radius of the HII region
if ~keyword_set(radius) then radius=80.
dist=1.37e+03 & theta=atan(radius/dist) & theta=theta*!radeg
theta0=theta/2.
;
if ~keyword_set(center) then center=[80.224456,0.7842234]
;
if ~keyword_set(xticks) then xticks=3
;
;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;; READ IN ALL OF THE CGPS FITS FILES AND THEIR COORDINATES ;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

fnames=['CGPS_MA1_1420_MHz_I_image.fits','CGPS_MA2_1420_MHz_I_image.fits',$
        'CGPS_MB1_1420_MHz_I_image.fits','CGPS_MB2_1420_MHz_I_image.fits',$
        'CGPS_MC1_1420_MHz_I_image.fits','CGPS_MC2_1420_MHz_I_image.fits',$
        'CGPS_MD1_1420_MHz_I_image.fits','CGPS_MD2_1420_MHz_I_image.fits',$
        'CGPS_ME1_1420_MHz_I_image.fits','CGPS_ME2_1420_MHz_I_image.fits','CGPS_ME3_1420_MHz_I_image.fits','CGPS_ME4_1420_MHz_I_image.fits','CGPS_ME5_1420_MHz_I_image.fits',$ 
        'CGPS_MEJ1_1420_MHz_I_image.fits','CGPS_MEJ2_1420_MHz_I_image.fits',$
        'CGPS_MEK1_1420_MHz_I_image.fits','CGPS_MEK2_1420_MHz_I_image.fits',$
        'CGPS_MEL1_1420_MHz_I_image.fits','CGPS_MEL2_1420_MHz_I_image.fits',$
        'CGPS_MEQ1_1420_MHz_I_image.fits','CGPS_MEQ2_1420_MHz_I_image.fits',$
        'CGPS_MER2_1420_MHz_I_image.fits',$
        'CGPS_MES1_1420_MHz_I_image.fits','CGPS_MES2_1420_MHz_I_image.fits',$
        'CGPS_MET1_1420_MHz_I_image.fits','CGPS_MET2_1420_MHz_I_image.fits',$
        'CGPS_MEU1_1420_MHz_I_image.fits','CGPS_MEU2_1420_MHz_I_image.fits',$
        'CGPS_MEV1_1420_MHz_I_image.fits','CGPS_MEV2_1420_MHz_I_image.fits',$
        'CGPS_MEW1_1420_MHz_I_image.fits','CGPS_MEW2_1420_MHz_I_image.fits',$
        'CGPS_MEX1_1420_MHz_I_image.fits','CGPS_MEX2_1420_MHz_I_image.fits',$
        'CGPS_MEY1_1420_MHz_I_image.fits','CGPS_MEY2_1420_MHz_I_image.fits',$
        'CGPS_MEZ1_1420_MHz_I_image.fits','CGPS_MEZ2_1420_MHz_I_image.fits',$
        'CGPS_MF1_1420_MHz_I_image.fits','CGPS_MF2_1420_MHz_I_image.fits',$;'CGPS_MF3_1420_MHz_I_image.fits','CGPS_MF4_1420_MHz_I_image.fits','CGPS_MF5_1420_MHz_I_image.fits',$
        'CGPS_MG1_1420_MHz_I_image.fits','CGPS_MG2_1420_MHz_I_image.fits',$;'CGPS_MG3_1420_MHz_I_image.fits','CGPS_MG4_1420_MHz_I_image.fits','CGPS_MG5_1420_MHz_I_image.fits',$
        'CGPS_MH1_1420_MHz_I_image.fits','CGPS_MH2_1420_MHz_I_image.fits',$;'CGPS_MH3_1420_MHz_I_image.fits','CGPS_MH4_1420_MHz_I_image.fits','CGPS_MH5_1420_MHz_I_image.fits',$        
        'CGPS_MIJ1_1420_MHz_I_image.fits','CGPS_MIJ2_1420_MHz_I_image.fits',$
        'CGPS_MK1_1420_MHz_I_image.fits','CGPS_MK2_1420_MHz_I_image.fits',$
        'CGPS_ML1_1420_MHz_I_image.fits','CGPS_ML2_1420_MHz_I_image.fits',$
        'CGPS_MM1_1420_MHz_I_image.fits','CGPS_MM2_1420_MHz_I_image.fits',$
        'CGPS_MN1_1420_MHz_I_image.fits','CGPS_MN2_1420_MHz_I_image.fits',$
        'CGPS_MO1_1420_MHz_I_image.fits','CGPS_MO2_1420_MHz_I_image.fits',$
        'CGPS_MP1_1420_MHz_I_image.fits','CGPS_MP2_1420_MHz_I_image.fits',$        
        'CGPS_MQ1_1420_MHz_I_image.fits','CGPS_MQ2_1420_MHz_I_image.fits',$
        'CGPS_MR1_1420_MHz_I_image.fits','CGPS_MR2_1420_MHz_I_image.fits',$        
        'CGPS_MST1_1420_MHz_I_image.fits','CGPS_MST2_1420_MHz_I_image.fits',$       
        'CGPS_MU1_1420_MHz_I_image.fits','CGPS_MU2_1420_MHz_I_image.fits',$
        'CGPS_MV1_1420_MHz_I_image.fits','CGPS_MV2_1420_MHz_I_image.fits',$
        'CGPS_MW1_1420_MHz_I_image.fits','CGPS_MW2_1420_MHz_I_image.fits',$        
        'CGPS_MX1_1420_MHz_I_image.fits','CGPS_MX2_1420_MHz_I_image.fits',$
        'CGPS_MY1_1420_MHz_I_image.fits','CGPS_MY2_1420_MHz_I_image.fits']


glmins=[1.2875e+02,1.2875e+02,$
        1.2475e+02,1.2475e+02,$
        1.2075e+02,1.2075e+02,$
        1.1675e+02,1.1675e+02,$
        1.1275e+02,1.1275e+02,1.1275e+02,1.1275e+02,1.1275e+02,$
        6.075e+01,6.075e+01,$
        5.675e+01,5.675e+01,$
        5.275e+01,5.275e+01,$
        1.9275e+02,1.9275e+02,$
        1.8875e+02,$
        1.8475e+02,1.8475e+02,$
        1.0875e+02,1.0875e+02,$
        1.7675e+02,1.7675e+02,$
        1.7275e+02,1.7275e+02,$
        1.6875e+02,1.6875e+02,$
        1.6475e+02,1.6475e+02,$
        1.6075e+02,1.6075e+02,$
        1.5675e+02,1.5675e+02,$
        1.0875e+02,1.0875e+02,$;1.0875e+02,1.0875e+02,1.0875e+02,$
        1.0475e+02,1.0475e+02,$;1.0475e+02,1.0475e+02,1.0475e+02,$
        1.0075e+02,1.0075e+02,$;1.0075e+02,1.0075e+02,1.0075e+02,$
        9.675e+01,9.675e+01,$
        9.275e+01,9.275e+01,$
        8.875e+01,8.875e+01,$
        8.475e+01,8.475e+01,$
        8.075e+01,8.075e+01,$
        7.675e+01,7.675e+01,$
        7.275e+01,7.275e+01,$
        6.875e+01,6.875e+01,$
        6.475e+01,6.475e+01,$
        1.5275e+02,1.5275e+02,$
        1.4875e+02,1.4875e+02,$
        1.4475e+02,1.4475e+02,$
        1.4075e+02,1.475e+02,$
        1.3675e+02,1.3675e+02,$
        1.3275e+02,1.375e+02]

gbmins=[-1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,7.000,11.000,15.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$;7.000,11.000,15.000,$
        -1.000,3.000,$;7.000,11.000,15.000,$
        -1.000,3.000,$;7.000,11.000,15.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000,$
        -1.000,3.000]
        

;
; Set up the coordinates for each file
dl=-4.9999994e-03 & db=4.9999994e-03
def_l=(findgen(1024)-513)*dl & def_b=(findgen(1024)-513)*db ; to simplify typing

; Set the colors for the contours
em_levels=findgen(40)+1     
em_colors=findgen(40)*6
if keyword_set(reverse) then em_colors=reverse(em_colors)

alldata=[]

; Loop over all of the FITS files. Analyze then plot all of the ones
;    within [xmin,xmax] and [ymin,ymax]
for i=0,n_elements(fnames)-1 do begin
   case (i eq 0) of
      1: begin
         fname = '/data/dan/CGPS/all/' + fnames[i]
         data  = mrdfits(fname,0,hdr,status=status,/silent)
         data[where(~finite(data))] = 0
         alldata=[alldata,data]
         gl    = def_l + glmins[i]
         gb    = def_b + gbmins[i]
         if min(gl) lt xmax and max(gl) gt xmin and $
            min(gb) lt ymax and max(gb) gt ymin then begin
               contour,data,gl,gb,xrange=[xmax,xmin],yrange=[ymin,ymax],$
                       /isotropic,/fill,ytitle='Galactic Latitude',$
                       xtitle='Galactic Longitude',title=title,/xstyle,/ystyle,$
                       c_colors=em_colors,levels=em_levels,$
                       charsize=2.5,charthick=2.5,xticks=xticks
            endif else begin
               x=findgen(2)-1e10
               plot,x,x,xrange=[xmax,xmin],yrange=[ymin,ymax],$
                    /isotropic,ytitle='Galactic Latitude',$
                    xtitle='Galactic Longitude',title=title,$
                    /xstyle,/ystyle,charsize=2.5,charthick=2.5,xticks=xticks
            endelse
      end
      0: begin
         fname = '/data/dan/CGPS/all/' + fnames[i]
         data  = mrdfits(fname,0,hdr,status=status,/silent)
         data[where(~finite(data))] = 0
         alldata=[alldata,data]
         gl    = def_l + glmins[i]
         gb    = def_b + gbmins[i]
         if min(gl) lt xmax and max(gl) gt xmin and $
            min(gb) lt ymax and max(gb) gt ymin then $
               contour,data,gl,gb,/overplot,/fill,c_colors=em_colors,$
                       levels=em_levels
      end
   endcase
endfor
;
; Print out the average brightness temp
print,avg(alldata)
;
; Fix the axes
axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 10),xtitle='',$
     xthick=2.5,/xstyle
axis,xaxis=1,xrange=[xmax,xmin],xtickname=replicate(' ', 10),xtitle='',$
     xthick=2.5,/xstyle
axis,yaxis=0,xrange=[ymax,ymin],ytickname=replicate(' ', 10),ytitle='',$
     ythick=2.5,/ystyle
axis,yaxis=1,xrange=[ymax,ymin],ytickname=replicate(' ', 10),ytitle='',$
     ythick=2.5,/ystyle
;
;
; Draw a cirlce outlining the HII region 
if keyword_set(circle) then begin 
   dist=1.37e+03 & theta=atan(radius/dist) & theta=theta*!radeg
   tvcircle,theta,center[0],center[1],!green,/data,thick=5
endif
;
;
;
;
; Make a scale bar showing brightness temp by creating a contour of levels
if keyword_set(sclbar) then begin
   scl=make_array(2,n_elements(em_levels))
   hst=n_elements(em_levels) - 1 ; highest index
   for i=0,hst do begin & scl[0,i]=em_levels[i] & scl[1,i]=em_levels[i] & endfor
   lab=textoidl('T_B (K)')
   ;
   ; Plot the scale bar
   position=[.935,.15,.96,.80]
   contour,scl,findgen(2),em_levels,/noerase,title='',xtitle='',ytitle='',$
           position=position,c_colors=em_colors,levels=em_levels,xticks=1,$
           xtickname=replicate(' ',2),charsize=1.3,/fill,xminor=1,yminor=1,/ystyle,$
           yticks=4,yrange=[min(em_levels),max(em_levels)] ;,ytickv=ticks
   ;
   ; Write label for scale bar
   xyouts,position[0]+.04,position[1]+.325,lab,align=0.5,charsize=2.5,charthick=2,$
          /normal,orientation=270
   ;
endif
;
;
; Use bignecalc procedure to calculate the electron density using the
;           emission measure
if keyword_set(necalc) then bignecalc,size=radius*2,pathlength=radius
;
;
; Assume the HII region is a Stromgren sphere. Calculate the ionizing
;     flux by summing the fluxes of all of the OB stars
if keyword_set(strom) then begin
   ; Read and plot stars from Wright et al 2015 in MT91
   fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' '
   read_table, fname, data=data, /silent
   mt91w=data.mt91
   nw=n_elements(mt91w)
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   sptype = data.sptype
   sptype = strtrim(sptype,2)
   masses=data.mass
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   glactc, ra, dec, 2000., glongw, glatw, 1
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
              49.87, 49.29,  24.84,   24.26,$ ;O3V     0 
              49.68, 49.06,  24.72,   24.09,$ ;O4V     1
              49.59, 48.94,  24.66,   24.01,$ ;O4.5V   2
              49.49, 48.83,  24.59,   23.93,$ ;O5V     3
              49.39, 48.70,  24.52,   23.83,$ ;O5.5V   4
              49.29, 48.56,  24.45,   23.72,$ ;O6V     5
              49.18, 48.46,  24.37,   23.65,$ ;O6.5V   6 
              49.06, 48.32,  24.28,   23.53,$ ;O7V     7
              48.92, 48.11,  24.17,   23.36,$ ;O7.5V   8
              48.75, 47.86,  24.03,   23.14,$ ;O8V     9
              48.61, 47.55,  23.92,   22.85,$ ;O8.5V   10
              48.47, 47.17,  23.80,   22.50,$ ;O9V     11
              48.26, 46.63,  23.62,   21.99,$ ;O9.5V   12
              48.02, 45.82,  23.40,   21.20,$ ;B0V     13
              47.71, 45.36,  23.12,   20.77,$ ;B0.5V   14
              ;III                                     
              49.98, 49.42,  24.83,   24.27,$ ;O3III   15
              49.86, 49.23,  24.71,   24.08,$ ;O4III   16
              49.78, 49.11,  24.64,   23.97,$ ;O4.5III 17
              49.72, 49.01,  24.58,   23.88,$ ;O5III   18
              49.64, 48.90,  24.51,   23.77,$ ;O5.5III 19
              49.56, 48.81,  24.43,   23.69,$ ;O6III   20
              49.46, 48.64,  24.33,   23.52,$ ;O6.5III 21
              49.36, 48.50,  24.24,   23.38,$ ;O7III   22
              49.12, 48.09,  24.00,   22.98,$ ;O8III   23
              49.01, 47.87,  23.89,   22.75,$ ;O8.5III 24
              48.86, 47.47,  23.74,   22.35,$ ;O9III   25
              48.67, 46.81,  23.55,   21.69,$ ;O9.5III 26
              48.39, 46.24,  23.27,   21.12,$ ;B0III   27
              48.06, 45.66,  22.93,   20.54,$ ;B0.5III 28
              ;I
              50.10, 49.53,  24.82,   24.25,$ ;O3I     29
              50.02, 49.34,  24.70,   24.02,$ ;O4I     30
              49.98, 49.29,  24.63,   23.94,$ ;O4.5I   31
              49.93, 49.17,  24.56,   23.80,$ ;O5I     32
              49.87, 49.06,  24.48,   23.67,$ ;O5.5I   33
              49.82, 48.98,  24.41,   23.57,$ ;O6I     34
              49.75, 48.86,  24.31,   23.42,$ ;O6.5I   35
              49.57, 48.56,  24.08,   23.08,$ ;O7.5I   36
              49.50, 48.42,  23.99,   22.91,$ ;O8I     37
              49.37, 48.14,  23.84,   22.60,$ ;O8.5I   38
              49.24, 47.73,  23.68,   22.17,$ ;O9I            39
              49.04, 46.94,  23.44,   21.35,$ ;O9.5I          40
              ;Wolf-Rayet Stars                               
              49.40, -999,   -999,    -999, $ ;WN7            41
              49.40, -999,   -999,    -999, $ ;WC4            42
              48.90, -999,   -999,    -999, $ ;WC6            43
              ;Binary companions                              
              50.16, -999,   -999,    -999, $ ;O3If+06V       44
              50.20, -999,   -999,    -999, $ ;O5I+O3.5III    45       
              50.04, -999,   -999,    -999, $ ;O6I+O5.5III    46
              49.16, -999,   -999,    -999, $ ;O7V+O9V        47
              48.46, -999,   -999,    -999, $ ;O9.5+B0V       48
              49.56, -999,   -999,    -999, $ ;WN7+O7V        49
              49.32, -999,   -999,    -999, $ ;WC6+O8III      50
              49.43, -999,   -999,    -999, $ ;O6IV+O9III     51
              50.03, -999,   -999,    -999, $ ;O7I+O6I+O9V    52
              49.74, -999,   -999,    -999, $ ;O7I+O9I        53
              49.42, -999,   -999,    -999, $ ;O9III+O8III    54
              ;Later B stars                                  
              0,        0,      0,       0]                 ; 55 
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
   ; Sum the ionizing fluxes of the OB stars
   bigQHtotal=[] & bigQHetotal=[]
   littleqHtotal=[] & littleqHetotal=[]
   for i=0,nw-1 do begin
      x=where(types eq sptype[i],count)
      if count gt 1 then x=min(x)
      index=indexes[x] & index=4*index
      bigQHtotal=[bigQHtotal,QHQHeqHqHe[index]]
      bigQHetotal=[bigQHetotal,QHQHeqHqHe[index+1]]
      littleQHtotal=[littleQHtotal,QHQHeqHqHe[index+2]]
      littleQHetotal=[littleQHetotal,QHQHeqHqHe[index+3]]
   endfor


   ; Same thing, but for the stars in Sternberg et al. 2017
   fname='/home/danryb/Cygnus/data/newstars/newstars.dat'
   data=' '
   read_table, fname, data=data, /silent
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   sptype = data.sptype
   num = n_elements(rah)
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   glong = fltarr(num) & glat = fltarr(num)
   glactc, ra, dec, 2000., glong, glat, 1

   newfluxes = [49.56,49.06,49.66,49.12,49.31,$
                48.81,48.95,-999,-999,-999,-999,$
                48.24,48.24,48.24,48.53,48.53,48.53,$
                48.53,48.53,46.50,46.50,46.80,46.80,$
                46.78,45.52,45.52,45.52,45.52,45.52,45.52,$
                45.52,45.52]
   bigQHtotal = [bigQHtotal,newfluxes]





   
   ;
   ;
   ; IDL can't handle numbers this big, so factor out 10^47 and use log
   ;    properties to calculate the rest
   addpower=bigQHtotal-47 & addpower=10^addpower
   totalQh=47+alog10(total(addpower)) ; log(total number of ionizing photons/s)

   ; Calculate the electron density assuming a Stromgren sphere
   ;   with S*=total ionizing flux in the region
   c1=(3./(4.*!pi))^(1./2.)     ; (3/4pi)^1/2
   n=10.^(totalQh/2.)           ; S*^1/2
   print,radius
   r=(radius*3.085677e18)^(-3./2.) ; R^-3/2
   c2=(3e-13)^(-1./2.)             ; alpha^-1/2
   stromne=c1*c2*n*r
   fmt='(a44,1x,f9.4)'
   print,'Electron density assuming Stromgren sphere :',stromne,format=fmt
   r=((findgen(200)+1)*3.085677e18)^(-3./2.)
   stromne=c1*c2*n*r
   ytickv=[0,1,2,3,4]
   ytickname=[textoidl('10^{0}'),textoidl('10^{1}'),$
              textoidl('10^{2}'),textoidl('10^{3}'),$
              textoidl('10^{4}')]
   
   plot,findgen(200)+1,alog10(stromne),xtitle='r (pc)',$
        ytitle=textoidl('n_e (cm^{-3})'),ytickv=ytickv,$
        ytickname=ytickname,charsize=2.5,charthick=2.0,thick=2.0
endif
;
;
;
;
; Plot the stars 
if Keyword_Set(stars) then oplotstars,color=!yellow,size=symsize
;
;
; Plot the WISE HII regions 
if keyword_set(hii) then oplothii,color=!blue,size=symsize
;oplothii
;
; Show the location of the probable SNe(s) using a big X
if keyword_set(xray) then begin
   xrayra  = [tenv(20,32,07)]
   xraydec = [tenv(41,30,30)]
   glactc,xrayra,xraydec,2000,xraygl,xraygb,1
   names = ['J2031+4130','J2032+4127']
   align=0.5
   oplot,[xraygl],[xraygb],psym=7,color=!white,thick=5,$
         symsize=3
   xyouts,[xraygl],[xraygb]+(ymax-ymin)*.1,'J2031+4130',charthick=3.0,$
          charsize=2.0,align=align
endif
;
if keyword_set(cygcenter) then begin
   xrayra  = [tenv(20,33,16)]
   xraydec = [tenv(41,18,45)]
   glactc,xrayra,xraydec,2000,xraygl,xraygb,1
   oplot,[xraygl],[xraygb],psym=7,color=!red,thick=5,$
         symsize=3
endif
;
;;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
