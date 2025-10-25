pro plt_cfahdr,help=help
;+
;
;   plt_CfAhdr.pro     annotate plot with header values for CfA
;   --------------     1.2m mini telescope CO data
;                      assumes data are in !b[0] 
;
; 
; V8.0 09jun16 tmb+drr
;-
if keyword_set(help) then begin & get_help,'plt_cfahdr' & return & end
;
on_error,!debug ? 0 : 2
compile_opt idl2      ; all integers are 32bit longwords by default
                      ; forces array indices to be [] 
@CT_IN
; top level of info
;
sscn='Offset='+fstring(!b[0].beamxoff,'(I3)')+'"'
xyouts,0.04,.9,sscn,/normal,charsize=2.0,charthick=2.0, $
  color=!cyan                   ; position offset
                                ; between CfA  position and input (l,b)
src=strtrim(string(!b[0].source),2)
xyouts,.02,.94,src,/normal,charsize=2.5,charthick=2.5, $
       color=!magenta                                        ; src name
;
;sscn=fstring(!b[0].scan_num,'(I7)')    ; record number in datafile is scan number
;xyouts,.35,.94,sscn,/normal,charsize=2.5,charthick=2.5, $
;       color=!purple
;qqq='Vsrc= ' + fstring(!b[0].vel/1.0d3,'(f9.2)')
;xyouts,.37,.94,qqq,/normal,charsize=1.5,charthick=1.5, $
;       color=!cyan                                           ; Source velocity km/sec
polid='CfA'
xyouts,.6,.94,polid,/normal,charsize=2.0,charthick=2.5,$
       color=!yellow                                         ; polarization
qqq=strtrim(string(!b[0].line_id),2)
xyouts,.75,.94,qqq,/normal,charsize=2.0,charthick=2.0, $
       color=!yellow                                           ; Line ID 
;;
qqq='L= ' + fstring(!b[0].l_gal,'(f6.3)')
xyouts,.2,.9,qqq,/normal,charsize=2.0,charthick=2.0,color=!yellow ; galactic longitude
qqq= 'B= ' + fstring(!b[0].b_gal,'(f6.3)')   
xyouts,.2,.85,qqq,/normal,charsize=2.0,charthick=2.0,color=!yellow ; galactic latitude 
;
qqq='Lpix= ' + fstring(!b[0].hor_offset,'(f8.3)')
xyouts,.4,.9,qqq,/normal,charsize=2.0,charthick=2.0,color=!green ; galactic longitude
qqq= 'Bpix= ' + fstring(!b[0].ver_offset,'(f8.3)')   
xyouts,.4,.85,qqq,/normal,charsize=2.0,charthick=2.0,color=!green ; galactic latitude 
;
;qqq='RMS= ' + fstring(!b[0].tsys,'(f5.3)')
;xyouts,.6,.9,qqq,/normal,charsize=2.0,charthick=2.0, $
;       color=!red                                            ; RMS  in Kelvin   
;
@CT_OUT
return
end
