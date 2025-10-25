pro grson,help=help
;+
; NAME:
;       GRSON
;
;            ======================
;            Syntax: grson,help=help
;            ======================
;
;   grson   Turn flag ON for showing BMARK regions (NREGIONS)
;   ----
;-
; V8+ 30aug2021 tmb toggle GRSmode
;-
if keyword_set(help) then begin & get_help,'grson' & return & endif
;
!GRSmode=1
;
return
end
