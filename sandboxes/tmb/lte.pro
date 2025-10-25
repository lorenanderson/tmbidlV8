pro lte,help=help,ps=ps,pfile=pfile,eps=eps
;+
; NAME: LTE
;       
;
; ====================================================================
; Syntax: lte,help=help,ps=ps,pfile=pfile,eps=eps
; ====================================================================
;
;   lte   calculates equivalent width of RRL transition dN 
;   ---   W=Tpk*FWHM [mK km/sec] 
;         currently this data file is hardwired
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file
;             /eps    creates .eps file
;                     *cannot* simultaneously invoke both \eps and \ps  
;             /pfile  prints to file
;
;-
; MODIFICATION HISTORY:
;
; V8.0 6may2020 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
!deja_vu=0
;
if Keyword_Set(help) then begin & get_help,'lte' & return & endif 
if Keyword_Set(ps) and Keyword_Set(eps) then begin
   print,('ERROR ! : Cannot simultaneously invoke \ps and \eps')
   get_help,'lte' & return & endif 
;
   pname='/home/bania/papers/he3/pne/pnefigs/LTErrlPlot'
   Delta=textoidl('\Delta') & sdn=Delta+'N'
   title= 'LTE Test using '+textoidl('W_{\Delta N}')
   title=title+' / '+textoidl('W_\alpha')+' Ratio '
   title=title+'where W = '+textoidl('T_{pk} \times \DeltaV_{FWHM}')
   subtitle='+/- 1 '+textoidl('\sigma')+' error bars are the size of '
   subtitle=subtitle+'the plotted symbols'
   title=' ' & subtitle=' '
;
   xtitle='Change in Principle Quantum Number'
   ytitle='Ratio'
;
if Keyword_Set(ps) then printon,pname
;printon,pname
if Keyword_Set(eps) then begin &
   printon,pname,/eps & title='' & subtitle='' & endif 
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
; store EW and sigEW for each dN order
;
lte=fltarr(7) & siglte=fltarr(7) 
ratio=fltarr(7) & sigratio=fltarr(7)
;
; xoff offsets the x-position for clarity in plots 
;
xoff=fltarr(4) & xoff=[-0.15,-0.05,+0.05,+0.15]
xval=findgen(7)+1.
;
fname=strarr(4)
fname=['/home/bania/papers/he3/pne/data/R3242.dat', $
       '/home/bania/papers/he3/pne/data/R6543.dat', $
       '/home/bania/papers/he3/pne/data/N6826.dat', $
       '/home/bania/papers/he3/pne/data/N7009.dat']
;
printfile='/home/bania/papers/he3/pne/data/RRLorderRATIOS.dat'
if Keyword_Set(pfile) then openw,lun,printfile,/get_lun
;
for loop=0,3 do begin
;for loop=0,0 do begin
;  file=fname[0]                ; hardwire for R3242
   file=fname[loop]                   
;
data=' '
;
read_table,file,data=data,/silent
;
; eliminate the He RRL measurments
;
trans=data.trans & idx=where(strmid(trans,0,2) ne 'He')
data=data[idx]
;
kount=n_elements(data)
print,'number of non He data points is ',kount
;
; filter by dN and generate average and sigma
; for each dN weighted by integration time
;
print
msg= 'Source  Trans dN  Tintg    Tp  sigT   FWHM sigW'
msg1='                    hr     mK   mK    km/s km/s'
msg=msg+'     EW    sigEW '
msg1=msg1+'  mK km/s mK km/s'
print,msg & print,msg1 & print
fmt0='(a-8,1x,a-6,i1,1x,f6.2,1x,f6.2,1x,f4.2,1x,f6.2,1x,f4.2, '
fmt0=fmt0+'1x,f8.2,1x,f6.2)'
;
for i=0,6 do begin ; loop through all Delta N's
      src=data.source  & trans=data.trans & dn=data.dn
      tpk=data.tpk     & sigtpk=data.sigtpk
      fwhm=data.fwhm   & sigfwhm=data.sigfwhm
      tintg=data.tintg & epoch=data.epoch
;
      order=i+1
      idx=where(dn eq order)
      n=n_elements(idx)& dn=dn[idx]
      tim=tintg[idx] & trans=trans[idx]
      t=tpk[idx]     & sigt=sigtpk[idx]
      wid=fwhm[idx]  & sigwid=sigfwhm[idx]
;
; calculate equivalent width and its error
; weighted by integration time       
;
      sumtime=total(tim)
      a=tim/sumtime ; normalize weighting factors 
      tbar=total(a*t) & widbar=total(a*wid)
; Nazar found bug 
;      sigtbar=  sqrt(total(a*sigt)^2)
;      sigwidbar=sqrt(total(a*sigwid)^2)
      sigtbar=  sqrt(total((a*sigt)^2))
      sigwidbar=sqrt(total((a*sigwid)^2))
;
      ew=tbar*widbar
      rtbar=(sigtbar/tbar) & rwidbar=(sigwidbar/widbar)
      sigew=ew*sqrt(rtbar^2 + rwidbar^2)
;      
      lte[i]=ew & siglte[i]=sigew
;
;     two sources have no H171eta detection
      ;
      if (src[i] eq 'NGC6826' and i eq 6) or $
         (src[i] eq 'NGC7009' and i eq 6) then begin
         lte[i]=!Values.F_NAN & siglte[i]=!Values.F_NAN
      endif
         ;
; print out results
;      
      for j=0,n-1 do begin
      print,src[j],trans[j],dn[j],tim[j],t[j],sigt[j], $
               wid[j],sigwid[j],ew,sigew,format=fmt0
;              
      endfor ; j loop
print
endfor ; i loop
;
ewalpha=lte[0] & sigalpha=siglte[0]
ratio=lte/ewalpha
ralpha=sigalpha/ewalpha
rdn=siglte/lte
sigratio=ratio*sqrt(ralpha^2 + rdn^2)
;
msg0='3-Helium PNe Sample RRL LTE Line Ratio Test'
msg1='Source   dN    EW    sigEW  Ratio  sigR  Xval'
msg2='            mK km/s mK km/s        10^3'
print,msg0 & print,msg1 & print,msg2
;
; Print header to file only once...
;
if ~!deja_vu and Keyword_Set(pfile) then begin
   printf,lun,msg0 & printf,lun,msg1 & printf,lun,msg2
   !deja_vu=1
endif   
;
npts=n_elements(lte)
x=xval+xoff[loop]
fmt='(a-8,i2,1x,f8.2,1x,f5.2,3x,f5.3,1x,f5.3,1x,f4.2)'
for i=0,npts-1 do begin
   print,src[j],xval[i],lte[i],siglte[i],$
         ratio[i],1.e3*sigratio[i],x[i],format=fmt
    if Keyword_Set(pfile) then begin
       printf,lun,src[j],i+1,lte[i],siglte[i], $
              ratio[i],1.e3*sigratio[i],x[i],format=fmt
    endif
endfor   
;
; plot ratio vs dN
;
;if Keyword_Set(ps) or Keyword_Set(eps) then begin
   size=2.0 & thick=2.0
;  define symbols: circle, triangle,square,& diamond
   case loop of
      0: syms,1,1.5,1  ; N3242
      1: syms,2,2.0,1  ; N6543
      2: syms,3,1.5,1  ; N6826
      3: syms,4,2.0,1  ; N7009
   endcase
;      
   case loop of
      0:begin
        plot,x,ratio,psym=8,xtitle=xtitle,ytitle=ytitle, $
             xrange=[1,8],yrange=[-0.1,0.4],/xstyle,/ystyle, $
             title=title,subtitle=subtitle, $
             charsize=size,charthick=thick
        oploterror,x,ratio,sigratio,psym=3
        end
   else:begin
        oplot,x,ratio,psym=8
        oploterror,x,ratio,sigratio,psym=3
        end
endcase
;
zline
;
; Make the Legend
;
   al_legend,'LTE Ratio',linestyle=0,linsize=0.3, $
             pos=[0.71,0.72],/norm,  $
             charsize=2.0,charthick=2.0,box=0             
;
   items=['NGC 3242','NGC 6543','NGC 6823','NGC 7009']
   sym=[16,17,15,14] & symsize=[1.2,1.4,1.0,1.4]
   al_legend,items,/fill,psym=sym,symsize=symsize, $
             pos=[0.75,0.70],/norm, $
             charsize=2.0,charthick=2.0,spacing=2.5, $
             margin=1,box=0
;
;  plot the LTE ratios 
;                             ;
   plots,0.7,1.000  & plots,1.3,1.000,/continue  ; alpha
   plots,1.7,0.274  & plots,2.3,0.274,/continue   ; beta
   plots,2.7,0.126  & plots,3.3,0.126,/continue   ; gamma
   plots,3.7,0.0743 & plots,4.3,0.0743,/continue  ; delta
   plots,4.7,0.0457 & plots,5.3,0.0457,/continue  ; epsilon 
   plots,5.7,0.0337 & plots,6.3,0.0337,/continue  ; zeta
   plots,6.7,0.0244 & plots,7.3,0.0244,/continue  ; eta
;
;endif
endfor                          ; end of LOOP 
;
If Keyword_Set(pfile) then free_lun,lun
;
If Keyword_Set(ps) or Keyword_Set(eps) then printoff
;printoff
;
return
end
