pro bntest,help=help,ps=ps,eps=eps,print=print
;+
; NAME: BNTEST
;       
;
;       ==================================================
;       Syntax: bntest,help=help,ps=ps,eps=eps,print=print
;       ==================================================
;
;   bntest  test of baseline noise. calculates equivalent width 
;   ------  of each RRL transition (N,dN): W=Tpk*FWHM [mK km/sec] 
;           then calculates <W> for each dN and then
;           plots W/<W>(dN) vs N to assess BN   
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file
;             /eps    creates .eps file
;                     *cannot* simultaneously invoke both \eps and \ps
;             /print  prints source calculation info to file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 01oct2020 tmb - adapted from nlte.pro 
;      04oct2020 tmb - modified printed output 
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
!deja_vu=0
;
   pname='/home/bania/papers/he3/pne/pnefigs/bn3242'
   printfile='/home/bania/papers/he3/pne/info/bntest.dat'
;
if Keyword_Set(help) then begin & get_help,'bntest' & return & endif 
if Keyword_Set(ps) and Keyword_Set(eps) then begin
   print,('ERROR ! : Cannot simultaneously invoke \ps and \eps')
   get_help,'nlte' & return & endif 
;
if Keyword_Set(ps) then printon,pname
;
if Keyword_Set(eps) then begin &
   printon,pname,/eps & title='' & subtitle='' & endif 
;
if Keyword_Set(print) then openw,lun,printfile,/get_lun
;
   del = textoidl('\Delta')
   sdn = del +'N'
   toptitle='Change in Principle Quantum Number, '+sdn
   title= 'Baseline Noise Test using '+textoidl('W_{(N, \Delta N)}')
   title=title+' / '+textoidl('<W_{\Delta N}>')+' Ratio '
   title=' ' & subtitle=' '
;
   xtitle='Principle Quantum Number, N'
   ytitle=textoidl('W_{(N, \Delta N)}')
   ytitle=ytitle+' / '+textoidl('<W_{\Delta N}> - 1')
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
; xoff offsets the x-position for clarity in plots 
;
color=[!black,!red,!blue,!purple]
xoff=fltarr(4)
;xoff=[-0.15,-0.05,+0.05,+0.15]
xoff=[0.0,0.0,0.0,0.0]
; dN number array
xval=findgen(7)+1.
;
fname=strarr(4)
fname=['/home/bania/papers/he3/pne/data/N3242.dat', $
       '/home/bania/papers/he3/pne/data/N6543.dat', $
       '/home/bania/papers/he3/pne/data/N6826.dat', $
       '/home/bania/papers/he3/pne/data/N7009.dat']
;
;for loop=0,3 do begin
for loop=0,1 do begin
   file=fname[loop]                   
;
data=' '
;
read_table,file,data=data,/silent
;
; eliminate the He and CRRL measurments
;
trans=data.trans 
; delete He and C entries
idx=where(strmid(trans,0,2) ne 'He' and strmid(trans,0,1) ne 'C')
data=data[idx]
;; eliminate 'H' and appended strings 'g','b', etc to get N
trans=data.trans & ctrans=trans ; store full transition id 
trans=strmid(trans,1,3) & trans=float(trans)
data.trans=trans
src=data.source & dn=data.dn & epoch=data.epoch
;
kount=n_elements(data)
ratio=fltarr(kount) & sigratio=fltarr(kount)
absratio=fltarr(kount)
;
; calculate EW and sigEW 
;
tpk=data.tpk     & sigtpk=data.sigtpk
fwhm=data.fwhm   & sigfwhm=data.sigfwhm
ew=tpk*fwhm
sigew=ew*sqrt((sigtpk/tpk)^2 + (sigfwhm/fwhm)^2)
;
;print,'number of non He or C data points is ',kount
;
; filter by dN and generate average and sigma
; for each dN weighted by integration time
;
ewbar=make_array(7,/float,value=1.)
for i=0,5 do begin              ; loop through all Delta N's <= 6
    order=i+1
    idx=where(dn eq order)
    n=n_elements(idx)& ; dn=dn[idx]
    t=tpk[idx]     & sigt=sigtpk[idx]
    wid=fwhm[idx]  & sigwid=sigfwhm[idx]
; calculate equivalent width 
    ewdn=t*wid 
; average ew for this dn
    ewbar[i]=total(ewdn)/float(n_elements(ewdn))
; print out results
;
endfor ; i loop for dn 
;
; normalize each ew wrt its dn
;
for i=0,kount-1 do begin
    idx=fix(dn[i]-1)
    ratio[i]=ew[i]/ewbar[idx]
    sigratio[i]=sigew[i]/ewbar[idx]
    absratio[i]=abs(1.-ratio[i])*100. ; in %
 endfor   
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;goto,skip
;
; Print header to file only once...
;
msg0='3-He PNe Sample RRL Ratio Test'
msg1='Source Tran   dN  Tpk   EW     sigEW    Ratio   sigR    AbsR  Epoch'
msg2='                   mK  mK km/s mK km/s                    %     '
print,msg0 & print,msg1 & print,msg2
;
if KeyWord_Set(print) then begin
   printf,lun,msg0 & printf,lun,msg1 & printf,lun,msg2 
endif   
;
npts=kount
;
fmt='(a-8,a5,1x,f2.0,1x,f5.1,1x,f6.1,1x,f6.3,3x,f6.4,1x,f7.5,1x,f6.2,1x,a)'
for i=0,npts-1 do begin
   print,src[i],ctrans[i],dn[i],tpk[i],ew[i],sigew[i],$
         ratio[i],sigratio[i],absratio[i],epoch[i],format=fmt
endfor   
;
if KeyWord_Set (print) then begin
   for i=0,npts-1 do begin
   printf,lun,src[i],ctrans[i],dn[i],tpk[i],ew[i],sigew[i],$
              ratio[i],sigratio[i],absratio[i],epoch[i],format=fmt
   endfor   
   printf,lun 
endif
;
skip: 
; plot ratio vs dN
;
;if Keyword_Set(ps) or Keyword_Set(eps) then begin
   size=2.0 & thick=2.0
;  define symbols: circle, triangle,square,& diamond
   case loop of
      0: syms,1,2.0,1  ; N3242 circle
      1: syms,2,2.5,1  ; N6543 triangle
      2: syms,3,2.0,1  ; N6826 square
      3: syms,4,2.5,1  ; N7009 diamond
   endcase
;
ratio = ratio - 1
;
   case loop of
      0:begin
        plot,trans,ratio,psym=8,xtitle=xtitle,ytitle=ytitle, $
             xrange=[80.,180.], yrange=[-1.0,1.0],/xstyle,/ystyle, $
             title=title,subtitle=subtitle, $
             color=color[loop],charsize=size,charthick=thick
        oploterror,trans,ratio,sigratio,psym=3, $
                   color=color[loop]
        end
      else:begin
        oplot,trans,ratio,psym=8,color=color[loop]
        oploterror,trans,ratio,sigratio,psym=3,linestyle=loop, $
        color=color[loop]
        end
   endcase
   hline,0.,/no_value,color=!black
;
endfor                          ; end of LOOP 
;
; Make the Legend
;            
size=2.0 & thick=2.0
clr=!d.name eq 'PS' or !d.name eq 'EPS' ? !black : !white
tag,'NGC 3242',0.18,0.75,size=size,thick=thick,color=clr
tag,'NGC 6543',0.18,0.72,size=size,thick=thick,color=clr
;tag,'NGC 6826',0.18,0.69,size=size,thick=thick,color=clr
;tag,'NGC 7009',0.18,0.66,size=size,thick=thick,color=clr
;
for loop=0,1 do begin
   case loop of
      0: syms,1,1.5,1  ; N3242
      1: syms,2,2.5,1  ; N6543
      2: syms,3,2.0,1  ; N6826
      3: syms,4,2.0,1  ; N7009
   else: syms,1,1.5,1  ; Composite
   endcase
;
ypos= 0.76 - float(loop)*0.03
plots,0.16,ypos,/norm,psym=8,color=color[loop]
endfor
;
; now make dn annotation 
;
label=sdn+' =' & 
xyouts,85.,-0.95,label,alignment=0.5,charsize=size,charthick=thick, $
       color=clr
xyouts,90.,-0.95,'1',alignment=0.5,charsize=size,charthick=thick, $
       color=clr
xyouts,114.,-0.95,'2',alignment=0.5,charsize=size,charthick=thick, $
       color=clr
xyouts,130.,-0.95,'3',alignment=0.5,charsize=size,charthick=thick, $
       color=clr
xyouts,145.,-0.95,'4',alignment=0.5,charsize=size,charthick=thick, $
       color=clr
xyouts,155.,-0.95,'5',alignment=0.5,charsize=size,charthick=thick, $
       color=clr
xyouts,165.,-0.95,'6',alignment=0.5,charsize=size,charthick=thick, $
       color=clr

If Keyword_Set(ps) or Keyword_Set(eps) then printoff
If Keyword_Set(print) then free_lun,lun 
;
return
end
