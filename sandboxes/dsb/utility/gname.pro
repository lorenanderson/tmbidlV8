pro gname,lgal,bgal,src=src,info=info
;+
; NAME:
;       GNAME
;
;            ===========================================
;            Syntax: gname,l_gal,b_gal,src=src,info=info
;            ===========================================
;
;   gname  Utility to generate a galactic co-ordinate based source name.
;   -----  Name is based on !b[0].l_gal and !b[0].b_gal : 
;
;          Glll.lllsbb.bbb    where 's' is the sign +/-
;          Correctly parses ll.lll b.bbb when appropriate.
;
;          Stores source name string in !b[0].calstat
;
;   Keywords  'src' if set the source name string is returned
;
;             'info' gives help 
;
; MODIFICATION HISTORY:
; V6.0 11Aug2009 TMB 
;  6.1 20jan2010 TMB  inserted trap for missing galactic positions in header
;                     if !b[0].l_gal=!b[0].b_gal=0. then use
;                     RA/DEC/EPOCH in header to calculate galactic
;                     positions and put them in the header. this
;                     default turns out not to be the best choice, but
;                     worry about the fix if we ever observe 0.0,0.0
;                     which is after all not the true galactic center
; 
;      08feb2010 tmb  generalized to work outside the !b[0] structure
;                     which is to say it now can accept an input
;                     l_gal (deg) and b_gal (deg) and output the
;                     string to src=src
;
;      22sept2010 tmb tweaked to give help
;
;      22oct2011 tmb modified to make \info work correctly  
;
;      15feb2012 tmb cleaned up documentation 
;                    fixed logic on missing l,b in header
;                    now stores string in !b[0].rxobs which 
;                    is 32 bytes and can handle GVnames
;
;      01mar2012 tvw Removed assignment to !b[0] when not
;                    using tmbidl structure
;-
;
on_error,2
compile_opt idl2
;
; Give help if Keyword "info' is set 
;
if keyword_set(info) then begin
   print,'==========================================='
   print,'Syntax: gname,l_gal,b_gal,src=src,info=info'
   print,'==========================================='
   print,"src=' '"
   print,'gname,l_gal(deg),b_gal(deg),src=src'
   print,'Returns Gname in variable "src"'
   print
   return
endif
;
; Use the input lgal and bgal to generate the name
;
if n_params() ne 0 then goto,ignore_tmbidl_structure
;
; Otherwise get lgal and bgal from the tmbidl header
;
; If lgal and bgal are missing in header calculate from RA/Dec
if lgal eq 0. and bgal eq 0. then begin
   ra2lb,lgal,bgal & !b[0].l_gal=lgal & !b[0].b_gal=bgal
endif
;
lgal=!b[0].l_gal & bgal=!b[0].b_gal
;
;
ignore_tmbidl_structure:
;                           ;
gl=abs(lgal)     & gb=abs(bgal)
;
stgl1=fstring(lgal,'(f6.3)') & stgl2=fstring(lgal,'(f7.3)') 
stgb1=fstring(bgal,'(f6.3)') & stgb2=fstring(bgal,'(f7.3)')
;
case 1 of 
     gl lt 100.0 and gb lt 10.0: begin & stgl=stgl1 & stgb=stgb1 & end
     gl ge 100.0 and gb ge 10.0: begin & stgl=stgl2 & stgb=stgb2 & end
     gl lt 100.0 and gb ge 10.0: begin & stgl=stgl1 & stgb=stgb2 & end 
     gl ge 100.0 and gb lt 10.0: begin & stgl=stgl2 & stgb=stgb1 & end
     else: print,'This condition cannot possibly occur'
endcase                        
;
if strmid(stgl,0,1) eq ' ' then strput,stgl,'0'
if strmid(stgb,0,1) eq ' ' then strput,stgb,'+'
;
sname='G'+stgl+stgb
;
if keyword_set(src) then src=sname 
;
if !flag then print,lgal,bgal,' ==> ',sname
;
return
end
