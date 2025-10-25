pro lbebhis,ai,bi,rd=rd,help=help,ps=ps
;+
; NAME: LBEBHIS
;       
;        ============================================
;        Syntax: lbebhis,ai,bi,rd=rd,help=help,ps=ps
;        ============================================
;
;   lbebhis  HI EBHIS full sky ananlysis: produces profile 
;   -------  for a given position (ai,bi) in degrees. Galactic
;            latitude and longitude is default; RA and DEC may be 
;            used with keyword rd
;
;   **NOTE** This procedure uses !b[0].data . In order to properly
;            plot these data, !b[0].data must be an array of 945
;            elements. To set this, you must start TMBIDL with
;            the start_USER procedure:
;            TMBIDL-->start_USER,data_points=945    
;
;   PARAMETERS:  ai   - input position [deg]; default coord. sys. is Galactic longitude
;                bi   - input position [deg]; default coord. sys. is Galactic latitude
;
;   KEYWORDS:    rd   - take inputs ai and bi to be ra and dec [deg]                      
;                help - gives this help
;                ps   - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 24 June 2016 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) or n_params() lt 2 then begin & get_help,'lbebhis' & return & endif 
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
; convert default Galactic latitude and longitude to ra and dec 
;  
if ~keyword_set(rd) then begin & euler,ai,bi,ra,dec,select=2 & endif
;
oldplthdr=!plthdr
;
fname='/data/hi/ebhis/CAR_C16.fit'
ebhis=mrdfits(fname,0,hdr,status=status,/silent)
; 
; define ra, dec, and velocity arrays
; ra -> r_a and dec -> decl because ra and dec already exist as parameters
;
ra0=310. & dra=.0542733333333333 & r_a=findgen(407)-202.5 & r_a=reverse(r_a)
r_a=r_a*dra+ra0
dec0=29.0 & ddec=.0542733333333333 & decl=findgen(407) & decl=dec0+decl*ddec
v=findgen(945) & v=v-741.921630003202 & dv=1288.21496912415 & v=v*dv
v=v/1000. ; convert from m/s to km/s
;
; check for range
;
rai="Galactic Longitude" & deci="Galactic Latitude"
if keyword_set(rd) then begin & rai="RA" & deci="DEC" & endif
ra_err="Input " + rai + " is out of range"
dec_err="Input" + deci + " is out of range"
if ra lt min(r_a) or ra gt max(r_a) then begin & print,ra_err & return & endif
if dec lt min(decl) or dec gt max(decl) then begin & print,dec_err & return & endif
;
; find nearest points to plot spectrum at (ra_pt,dec_pt)
; use min in case of equally speced difference and take lowest of
; values
bdiff=r_a-ra & ldiff=decl-dec
ra_pt=min(where(abs(r_a-ra) eq min(abs(r_a-ra)))) 
dec_pt=min(where(abs(decl-dec) eq min(abs(decl-dec))))
;
x=ebhis[ra_pt,dec_pt,*] ; grab intensity at point
spect=fltarr(945)
for i=0,944 do begin & spect[i]=x[0,0,i] & endfor
;
;idx=where(spect lt 0) & spect[idx]=0
;
!b[0].data=spect
!b[0].delta_x = dv/1000.
!b[0].ref_ch = 1
!b[0].vel = -600
;
;scaley
velx
xx
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
chan
;
return
end
