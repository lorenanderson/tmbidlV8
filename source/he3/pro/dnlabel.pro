pro dnlabel,help=help,dn,dnlab
;+
; NAME: DNLABEL
;       
;
; ========================================================
; Syntax: dnlabel,help=help,dn,dnlab 
; ========================================================
;
;   dnlabel Uses input dn value to return a char label
;   ------- For dn up to 24 returns Greek symbol else
;           returns '(dn#)' 
;
;   KEYWORDS: /help   gives help
;
;-
; MODIFICATION HISTORY:
;
; V8.1 23may2020 tmb
;      23aug2020 tmb wrote of entire Greek alphabet 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'dnlabel' & return & endif 
;
if dn le 0 then begin & print,'ERROR! dn value zero or negative' & endif
   
;   
   case dn of
              1: dnlab=textoidl('\alpha')
              2: dnlab=textoidl('\beta')
              3: dnlab=textoidl('\gamma')
              4: dnlab=textoidl('\delta')
              5: dnlab=textoidl('\epsilon')
              6: dnlab=textoidl('\zeta')
              7: dnlab=textoidl('\eta')
              8: dnlab=textoidl('\theta')
              9: dnlab=textoidl('\iota')
             10: dnlab=textoidl('\kappa')
             11: dnlab=textoidl('\lambda')
             12: dnlab=textoidl('\mu')
             13: dnlab=textoidl('\nu')
             14: dnlab=textoidl('\xi')
             15: dnlab='$o$'
             16: dnlab=textoidl('\pi')
             17: dnlab=textoidl('\rho')
             18: dnlab=textoidl('\sigma')
             19: dnlab=textoidl('\tau')
             20: dnlab=textoidl('\upsilon')
             21: dnlab=textoidl('\phi')
             22: dnlab=textoidl('\chi')
             23: dnlab=textoidl('\psi')
             24: dnlab=textoidl('\omega')
           else: dnlab='('+strtrim(dn,2)+')'
          endcase
;
return
end
