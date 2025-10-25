pro grsoff,help=help
;+
; NAME:
;       GRSOFF
;
;            ======================
;            Syntax: grsoff,help=help
;            ======================
;
;   grsoff   Turn flag ON for showing BMARK regions (NREGIONS)
;   ----
;-
; V8+ 30aug2021 tmb  toggle GRSmode
;-
if keyword_set(help) then begin & get_help,'grsoff' & return & endif
;
!GRSmode=0
;
return
end
