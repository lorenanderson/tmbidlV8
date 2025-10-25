;+
; NAME: PRINTRFREQ
;       
;
;            ==============================================
;            Syntax: printRfreq,scanno,help=help
;            ==============================================
;
;   printrfreq  procedure to fetch and print the rest frequencies
;   ----------  for all spectra associated with a scan number
;
;               ===============================
;               SYNTAX: printrfreq, scan_number
;               ===============================                 
;
;   KEYWORDS: \help gives help on syntax and function 
;
; MODIFICATION HISTORY:
;
; V6.1  tmb 06march2011
;
;-
pro printrfreq,scan_number,help=help
;
on_error,2        ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if n_params() eq 0 or keyword_set(help) then begin
   print,' =========================================='
   print,' SYNTAX: printrfreq, scan_number, help=help'
   print,' =========================================='
   print,' Prints rest frequencies (MHz) for all spectra with a given scan_number'
return
endif
;
clearset
setscan,scan_number
clrstk
select
;
lineID=strarr(!acount)
freq=fltarr(!acount)
for i=0,!acount-1 do begin 
    get,!astack[i]
    lid=strtrim(string(!b[0].line_id),2)
    lineID[i]=lid
    rfreq=!b[0].rest_freq/1.d+6   ; rest frequency in MHz
    freq[i]=rfreq
endfor
;
; now sort this stuff correctly 
;
z=sort(lineID)
lineIDsort=lineID[z]
freqsort=freq[z]
;
scn=!b[0].scan_num
scn=strtrim(string(scn),2)
src=strtrim(string(!b[0].source),2)
label1=src+'   Scan# = '+scn
label2='lineID  Rest Frequency'
label3='MHz'
print
print,label1
print,label2
fmt='(a,4x,f9.4,1x,a)'
for i=0,!acount-1 do begin 
    case 1 of
         i eq 0: print,lineIDsort[i],freqsort[i],label3,format=fmt 
           else: print,lineIDsort[i],freqsort[i],format=fmt 
    endcase
endfor
;
return
end
