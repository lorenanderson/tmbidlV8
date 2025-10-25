pro n6543,help=help,print=print
;+
; NAME: N6543
;       
;
; ========================================================
; Syntax: n6543,help=help,print=print 
; ========================================================
;
;   n6543 Makes LaTeX deluxe table. 
;   ----- ==> Currently hardwired for 3He RRL: NGC6543
;
;   KEYWORDS: /help  - gives help
;             /print - prints to file
;
;-
; MODIFICATION HISTORY:
;
; V8.0 20aug2019 tmb
;      12may2020 tmb tweaked for N6543 edited data file
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'n6543' & return & endif 
;
;fname='/mnt/drang/data/gbt/he3/nsaves/line/11A_043/pne/N6543.dat'
;fname='/home/bania/papers/he3/pne/data/R6543.dat'
   fname='/home/bania/papers/he3/pne/data/N6543.dat'
data=' ' 
read_table,fname,data=data,header=header,/silent
;
src=data.source & trans=strtrim(data.trans,1) & dn=data.dn
tpk=data.tpk & sigtpk=data.sigtpk & fwhm=data.fwhm
sigfwhm=data.sigfwhm & rms=data.rms & tintg=data.tintg
;
print,header[0] & print,header[1] & print,header[2]
;
; LaTeX deluxetable code
;
tex1= '\begin{deluxetable}{lcrccccr}'
tex2= '%\tabletypesize{\scriptsize}'
tex3= '\tablecaption{\ngc{6543} Recombination Line Parameters \label{tab:n6543}}'
tex4= '\tablewidth{0pt}'
tex5= '\tablehead{'
tex6= '  \colhead{Transition} & \colhead{$\Delta$N} &'
tex7= '  \colhead{$T_{\rm L}$} & \colhead{$\sigma\,T_{\rm L}$} & '
tex8= '  \colhead{$\Delta{V}$} & \colhead{$\sigma\,\Delta{V}$} & '
tex9= '  \colhead{rms} &  \colhead{$t_{\rm intg}$} \\ '
tex10='  \colhead{} & \colhead{} & \colhead{(mK)} & \colhead{(mK)} & '
tex11='  \colhead{(\kms)} & \colhead{(\kms)} &'
tex12='  \colhead{(mK)} & \colhead{(hr)}'
tex13='} '
tex14='\startdata '
tex15='\enddata '
tex16='\end{deluxetable}'
;
fmt='(a-6," & ",i1," & ",f6.2," & ",f5.2," & ",'
fmt=fmt+'f4.1," & ",f5.2," & ",f5.3," & ",f5.1," \\")'
npt=n_elements(src)
;
print,tex1  & print,tex2  & print,tex3  & print,tex4  & print,tex5 &
print,tex6  & print,tex7  & print,tex8  & print,tex9  & print,tex10 &
print,tex11 & print,tex12 & print,tex13 & print,tex14
;
for i=0,npt-1 do begin
   print,trans[i],dn[i],tpk[i],sigtpk[i], $
         fwhm[i],sigfwhm[i],rms[i],tintg[i], $
         format=fmt
endfor
;
print,tex15 & print,tex16
;
;  Print LaTeX code and data to file 'table'
;
if Keyword_Set(print) then begin
;                                ;
   table='/home/bania/papers/he3/pne/tables/n6543.tex'  
   openw,lun,table,/get_lun 
;
   printf,lun,tex1  & printf,lun,tex2  & printf,lun,tex3  & printf,lun,tex4  &
   printf,lun,tex5  & printf,lun,tex6  & printf,lun,tex7  & printf,lun,tex8  &
   printf,lun,tex9  & printf,lun,tex10 & printf,lun,tex11 & printf,lun,tex12 &
   printf,lun,tex13 & printf,lun,tex14
;   
   for i=0,npt-1 do begin
   printf,lun,trans[i],dn[i],tpk[i],sigtpk[i], $
          fwhm[i],sigfwhm[i],rms[i],tintg[i], $
          format=fmt
endfor   
;
printf,lun,tex15 & printf,lun,tex16   
;
endif
;
If Keyword_Set(print) then free_lun, lun
;
return
end
