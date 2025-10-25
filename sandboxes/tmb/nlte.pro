pro nlte,help=help,ps=ps,eps=eps,print=print
;+
; NAME: NLTE
;       
;
; ====================================================================
; Syntax: nlte,help=help,ps=ps,eps=eps,print=print
; ====================================================================
;
;   nlte  calculates equivalent width of RRL transition dN 
;   ----  W=Tpk*FWHM [mK km/sec] 
;         currently this data file is hardwired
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
; V8.0 6may2020 tmb 
;      17jun2020 nb - modified to plot the ratio of expected LTE vs the result
;      01sep2020 tmb - modified extensively to test stuff
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
!deja_vu=0
;
if Keyword_Set(help) then begin & get_help,'nlte' & return & endif 
if Keyword_Set(ps) and Keyword_Set(eps) then begin
   print,('ERROR ! : Cannot simultaneously invoke \ps and \eps')
   get_help,'nlte' & return & endif 
;
   pname='/home/bania/papers/he3/pne/pnefigs/newLTE_Plot'
   printfile='/home/bania/papers/he3/pne/info/lteratio.dat'
;
if Keyword_Set(ps) then printon,pname
;printon,pname
if Keyword_Set(eps) then begin &
   printon,pname,/eps & title='' & subtitle='' & endif 

if Keyword_Set(print) then openw,lun,printfile,/get_lun
;
   del = textoidl('\Delta')
   sdn = del +'N'
   title= 'LTE Test using '+textoidl('W_{\Delta N}')
   title=title+' / '+textoidl('W_\alpha')+' Ratio '
   title=title+'where W = '+textoidl('T_{pk} \times \DeltaV_{FWHM}')
   subtitle='+/- 1 '+textoidl('\sigma')+' error bars are the size of '
   subtitle=subtitle+'the plotted symbols'
   title=' ' & subtitle=' '
;
   xtitle='Change in Principle Quantum Number, '
   xtitle= xtitle + sdn
;   ytitle='(Observed Line Ratio / LTE Ratio) - 1'
   ytitle='P'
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
color=[!black,!red,!blue,!purple]
xoff=fltarr(4)
;xoff=[-0.15,-0.05,+0.05,+0.15]
xoff=[0.0,0.0,0.0,0.0]
xval=findgen(7)+1.
;
fname=strarr(4)
;fname=['/mnt/drang/idl/tmbidlV8/sandboxes/nb/N3242.dat', $
;       '/mnt/drang/idl/tmbidlV8/sandboxes/nb/N6543.dat', $
;       '/mnt/drang/idl/tmbidlV8/sandboxes/nb/N6826.dat', $
;       '/mnt/drang/idl/tmbidlV8/sandboxes/nb/N7009.dat']
fname=['/home/bania/papers/he3/pne/data/N3242.dat', $
       '/home/bania/papers/he3/pne/data/N6543.dat', $
       '/home/bania/papers/he3/pne/data/N6826.dat', $
       '/home/bania/papers/he3/pne/data/N7009.dat']
;
for loop=0,3 do begin
;for loop=0, do begin
   file=fname[loop]                   
;
data=' '
;
read_table,file,data=data,/silent
;
; eliminate the He RRL measurments
;
;print,loop
trans=data.trans
idx=where(strmid(trans,0,2) ne 'He' and strmid(trans,0,1) ne 'C')
data=data[idx]
;
kount=n_elements(data)
;print,'number of non He or C data points is ',kount
;
; filter by dN and generate average and sigma
; for each dN weighted by integration time
;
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
      if i eq 9 then begin
         lte[i]=!Values.F_NAN & siglte[i]=!Values.F_NAN
      endif
;
; print out results
;
label='  Src  Trans dN  Tint  Tpk  errT FWHM  errW    EW    errEW'
print,label       
;
if KeyWord_Set(print) then printf,lun,label
;
fmt0='(a-8,a4,1x,i2,f6.1,2(f6.2,f5.2),1x,f7.2,f7.2)'
      for j=0,n-1 do begin
      print,src[j],trans[j],dn[j],tim[j],t[j],sigt[j], $
               wid[j],sigwid[j],ew,sigew,format=fmt0
;
      endfor ; j loop
      print
; 
if Keyword_Set(print) then begin
   for j=0,n-1 do begin
       printf,lun,src[j],trans[j],dn[j],tim[j],t[j],sigt[j], $
                  wid[j],sigwid[j],ew,sigew,format=fmt0
;
   endfor ; j loop
   printf,lun
endif   
;
endfor                          ; i loop
;
trueLTEratio = [1.00000,0.27399,0.12608,0.07432,0.04749,0.03370,0.02438]
;
ewalpha=lte[0] & sigalpha=siglte[0]
rto=lte/ewalpha
ralpha=sigalpha/ewalpha
rdn=siglte/lte
sigratio=rto*sqrt(ralpha^2 + rdn^2)

ratio = rto / trueLTEratio
;
; Print header to file only once...
;
msg0='3-Helium PNe Sample RRL LTE Line Ratio Test'
msg1='Source   dN    EW    sigEW  Ratio  sigR  Xval'
msg2='            mK km/s mK km/s        10^3'
print,msg0 & print,msg1 & print,msg2
;
if KeyWord_Set(print) then begin
   printf,lun,msg0 & printf,lun,msg1 & printf,lun,msg2 
endif   
;
npts=n_elements(lte)
x=xval+xoff[loop]
fmt='(a-8,i2,1x,f8.2,1x,f5.2,3x,f5.3,1x,f5.3,1x,f4.2)'
for i=0,npts-1 do begin
   print,src[j],xval[i],lte[i],siglte[i],$
         ratio[i],1.e3*sigratio[i],x[i],format=fmt
endfor   
;
if KeyWord_Set (print) then begin
   for i=0,npts-1 do begin
       printf,lun,src[j],xval[i],lte[i],siglte[i],$
              ratio[i],1.e3*sigratio[i],x[i],format=fmt
   endfor   
   printf,lun 
endif
;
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
        remove,[0],ratio,x
        plot,x,ratio,psym=8,xtitle=xtitle,ytitle=ytitle, $
             xrange=[1.5,7.5], yrange=[-1.0,0.5],/xstyle,/ystyle, $
             title=title,subtitle=subtitle, $
             color=color[loop],charsize=size,charthick=thick
        oploterror,x,ratio,sigratio,psym=-3,linestyle=loop, $
             color=color[loop]
        end
      else:begin
        remove,[0],ratio,x
        oplot,x,ratio,psym=8,color=color[loop]
        oploterror,x,ratio,sigratio,psym=-3,linestyle=loop, $
        color=color[loop]
        end
   endcase
   hline,0.,/no_value,color=!black
;
; Make the Legend
;            
;   
   items=['NGC 3242','NGC 6543','NGC 6826','NGC 7009']
   sym=[16,17,15,14]
;   symsize=[1.2,1.4,1.0,1.4]
   symsize=[2.0,2.5,2.0,2.5]
   linst=[0,1,2,3]
   al_legend,items,symsize=symsize, $
             /norm, pos=[0.2,0.35], $
             charsize=2.0,charthick=2.0,spacing=2.5, $
             margin=1,box=0,colors=color

   al_legend,linestyle = linst, pos = [0.15,0.35], /norm, box=0, $
             linsize = 0.1, spacing = 2.5, margin = 1, psym=-sym, $
             charsize = 0.5, symsize = symsize, colors=color
;
;endif
endfor                          ; end of LOOP 
;
;
If Keyword_Set(ps) or Keyword_Set(eps) then printoff
If Keyword_Set(print) then free_lun,lun 
;
return
end
