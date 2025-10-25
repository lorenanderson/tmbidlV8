pro nr_rms,dsig,help=help
;+
; NAME:
;       NR_RMS
;
;       =============================
;       SYNTAX: nr_rms,dsig,help=help
;       =============================
;
;   nr_rms  Calculate the rms in the current NREGIONs  
;   ------
;
;   OUTPUTS: dsig - rms in NREGIONs (current y-axis units)
;
;   KEYWORDS: help  -  gets this help 
;
;-
; MODIFICATION HISTORY:
; v8.1 tmb creates by modifying brms.pro  
;
;-
on_error,!debug ? 0 : 2
compile_opt idl2
if keyword_set(help) then begin & get_help,'nr_rms' & return & endif
;
clrstk
select
get,!astack[0]
hdr
rehash,/reset
sx
;
history=!b[0].history & deja_vu=string(history[0:2])
if deja_vu eq '' then begin
   comment="NO HISTORY for this spectrum: "
   scanid=fstring(!b[0].scan_num,'(i9)')
   print & print,comment+scanid & print
   return
endif
;
mask,dsig
label='RMS = '
print
print,label,dsig,format='(a,1x,f5.3)'
;
return
end
