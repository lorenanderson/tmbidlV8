pro first_eot,tau1=tau1,tau2=tau2,lte=lte,lgal=lgal,help=help
;+
; NAME:
;       first_eot
;
;         ======================================================================
;         Syntax: first_eot, tau1=tau1, tau2=tau2, lte=lte, lgal=lgal, help=help
;         ======================================================================
;
;   first_eot  procedure to calculate the observed intensity using the
;   ---------  equation of transfer for different cases in the two slab system.
;  
;
; KEYWORDS:
;            HELP - if set gives syntax help.
;            TAU1 - sets the optical depth for the first cloud from the source.
;                   value    thickness
;                     1      optically thin   tau << 1
;                     2      neither thin nor thick
;                     3      optically thick  tau >> 1
;            TAU2 - sets the optical depth for the second cloud from the source.
;                   value    thickness
;                     1      optically thin   tau << 1
;                     2      neither thin nor thick
;                     3      optically thick  tau >> 1
;            LTE  - determines the observed temperature of the system
;                   given the Rayleigh- Jeans limit of the Planck function.
;            LGAL - sets lgal keyword for radtrans.pro. (work in progress)
;
;
; MODIFICATION HISTORY:
;
; YOUR_NAME   CODING_DATE              MODIFICATION:
;  sji        06jul2021 to 23jul2021   Procedure Created
;  sji        04aug2021 to             Converted Code to Handle RJ Limit
;-
;
on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'first_eot' & return & endif
;
;
msg1='Must specify both optical depths! See syntax'
case 1 of
   ~Keyword_Set(tau1): begin
                       print,msg1
                       end
   ~Keyword_Set(tau2): begin
                       print,msg1
                       end
   else: begin & print & end
endcase
;
; Two Slab Eot
if Keyword_Set(tau1) and Keyword_Set(tau2) then begin
   
; Different cloud paramters for three thickness choices
;
   rec={cloud,d:0.d,vel:0.d,size:0.d,den:0.d,temp:0.d,sigma:0.d}
   blk={cloud}
  ; for tau1, always at 10kpc with size of 1kpc and dispersion 5 km/s
   cld1={cloud}
   cld1.d=10 & cld1.size=1000 & cld1.den=0.1 & cld1.temp=2500 & cld1.sigma=5
   cld2={cloud}
   cld2.d=10 & cld2.size=1000 & cld2.den=0.5 & cld2.temp=100 & cld2.sigma=5
   cld3={cloud}
   cld3.d=10 & cld3.size=1000 & cld3.den=1.5 & cld3.temp=15 & cld3.sigma=5
  ; for tau2, always at 5kpc with size 2kpc and dispersion 10 km/s
   cld4={cloud}
   cld4.d=5 & cld4.size=2000 & cld4.den=0.1 & cld4.temp=2000 & cld4.sigma=10
   cld5={cloud}
   cld5.d=5 & cld5.size=2000 & cld5.den=0.5 & cld5.temp=90 & cld5.sigma=10
   cld6={cloud}
   cld6.d=5 & cld6.size=2000 & cld6.den=1.5 & cld6.temp=10 & cld6.sigma=10
;
; Two optical depths, worked in as keywords
;
; First Slab:
if Keyword_Set(tau1) then begin
   print,'Enter initial intensity of source: '
   read,Io,  prompt='Initial Intensity [ergs s^-1 cm^-2 Hz^-1 Sr^-1]  = '
   case tau1 of
      1: x=cld1
      2: x=cld2
      3: x=cld3
      else: print,'Improper choice! See syntax'
   endcase
endif
;
if (tau1 eq 1) then begin
   S1=x.size/1000
   t1=x.den*x.size*0.972/(x.temp*x.sigma)  ;tau is 0.0078
   I=Io+(S1-Io)*t1
endif
;
if (tau1 eq 2) then begin
   S1=x.size/1000
   t1=x.den*x.size*0.972/(x.temp*x.sigma)  ;tau is 0.972
   I=Io*exp(-t1)+S1*(1-exp(-t1))
endif
;
if (tau1 eq 3) then begin
   S1=x.size/1000
   t1=x.den*x.size*0.972/(x.temp*x.sigma)  ;tau is 19.44
   I=S1
endif
;
; Second Slab:
if Keyword_Set(tau2) then begin
   case tau2 of
      1: y=cld4
      2: y=cld5
      3: y=cld6
      else: print,'Improper choice! See syntax'
   endcase
endif
;
units=' [ergs s^-1 cm^-2 Hz^-1 Sr^-1]'
align='                    '
if (tau2 eq 1) then begin
   S2=y.size/1000
   t2=y.den*y.size*0.972/(y.temp*y.sigma)  ;tau is 0.0097
   Is=I+(S2-I)*t2
   sInt=fstring(Is)
   print & print,'Observed Intensity ='+align+sInt+units & print
endif
;
if (tau2 eq 2) then begin
   S2=y.size/1000
   t2=y.den*y.size*0.972/(y.temp*y.sigma)  ;tau is 1.08
   Is=I*exp(-t2)+S2*(1-exp(-t2))
   sInt=fstring(Is)
   print & print,'Observed Intensity ='+align+sInt+units & print
endif
;
if (tau2 eq 3) then begin
   S2=y.size/1000
   t2=y.den*y.size*0.972/(y.temp*y.sigma)  ;tau is 29.16
   Is=S2
   sInt=fstring(Is)
   print & print,'Observed Intensity ='+align+sInt+units & print
endif
;
; lgal Keyword:
if Keyword_Set(lgal) then begin
   print,'Enter desired lgal value [MUST be between 1 & 359]:'
   read,deg, prompt=' lgal  = '
   print
endif
;
; LTE condition:
if Keyword_Set(lte) then begin
   print,'Enter temperature of source and slabs:'
   read,TempBg, prompt='Background Temperature [K]     = '
   pt1=TempBg*exp(-(t1+t2))
   read,Temp1,  prompt='Temperature of First Slab [K]  = '
   pt2=Temp1*(1-exp(-t1))*exp(-t2)
   read,Temp2,  prompt='Temperature of Second Slab [K] = '
   pt3=Temp2*(1-exp(-t2))

   T=pt1+pt2+pt3
   Temp=fstring(T) & units=' [K]'
   print & print,'Observed Temperature from the RJ Limit ='+Temp+units & print
endif
;
;
twoclouds=[x,y]
radtrans,clouds=twoclouds,/noclouds,lgal=deg
;
endif
;
return
end
