pro error,type,Tpk,sigTpk,Fwhm,sigFwhm,W,sigW,help=help
;+
; NAME: ERROR
;       
;
; ===========================================================
; Syntax: error,type,Tpk,sigTpk,Fwhm,sigFwhm,W,sigW,help=help
; ===========================================================
;
;   error calculates propogated error for product/ratio of two
;   ----- variables
;   type=1 => W = 1.065 Tpk FWHM i.e. area under Gaussian line
;        2 => W = Tpk/Fwhm i.e. ratio of these inputs
;        3 => W = Tpk Fwhm i.e. simple product of inputs               
;
;   KEYWORDS: /help   gives help
;
;-
; MODIFICATION HISTORY:
;
; V8.1 02jul23 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'error' & return & endif 
if n_params() lt 5 then begin &
      print,'ERROR !  Too few input parameters'
      get_help,'error' & return & endif
;
case type of 
   1: W=1.065*Tpk*Fwhm
   2: W=Tpk/Fwhm
   3: W=Tpk*Fwhm
   else: begin & print,'ERROR ! Bogus Type !' & return & end
endcase 
;
W2=W*W
t=(sigTpk/Tpk) ^2
f=(sigFwhm/Fwhm)^2
sigW=(t+f)*W2
sigW=sqrt(sigW)
;
print,'Variable = ',W
print,'Error = ',sigW
;
return
end
