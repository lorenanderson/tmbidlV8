pro newlte,help=help,ps=ps,eps=eps
;+
; NAME: NEWLTE
;       
;
; ====================================================================
; Syntax: newlte,help=help,ps=ps,eps=eps
; ====================================================================
;
; newlte  calculates equivalent width of RRL transition dN 
;   ---   W=Tpk*FWHM [mK km/sec] 
;         currently this data file is hardwired
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file
;             /eps    creates .eps file
;                     *cannot* simultaneously invoke both \eps and \ps  
;
;-
; MODIFICATION HISTORY:
;
; V8.0 6may2020 tmb 
;      17jun2020 nb - modified to plot the ratio of expected LTE vs the result
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
!deja_vu=0
;
if Keyword_Set(help) then begin & get_help,'newlte' & return & endif 
if Keyword_Set(ps) and Keyword_Set(eps) then begin
   print,('ERROR ! : Cannot simultaneously invoke \ps and \eps')
   get_help,'newlte' & return & endif 
;
;   pname='/home/bania/papers/he3/pne/pnefigs/LTErrlPlot'
   pname='/mnt/drang/idl/tmbidlV8/sandboxes/nb/LTEplot'
   Delta=textoidl('\Delta') & sdn=Delta+'N'
   title= 'LTE Test using '+textoidl('W_{\Delta N}')
   title=title+' / '+textoidl('W_\alpha')+' Ratio '
   title=title+'where W = '+textoidl('T_{pk} \times \DeltaV_{FWHM}')
   subtitle='+/- 1 '+textoidl('\sigma')+' error bars are the size of '
   subtitle=subtitle+'the plotted symbols'
   title=' ' & subtitle=' '
;
   xtitle='Change in Principle Quantum Number'
   ytitle='Observed Line Ratio / LTE Ratio'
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
lte=fltarr(14) & siglte=fltarr(14) 
ratio=fltarr(14) & sigratio=fltarr(14)
;
; xoff offsets the x-position for clarity in plots 
;
xoff=fltarr(5) & xoff=[-0.40,-0.20, 0, +0.20,+0.40]
xval=findgen(14)+1.
;
fname=strarr(5)
fname=['/mnt/drang/idl/tmbidlV8/sandboxes/nb/S206.dat', $
       '/mnt/drang/idl/tmbidlV8/sandboxes/nb/S209.dat', $
       '/mnt/drang/idl/tmbidlV8/sandboxes/nb/G29_9.dat', $
       '/mnt/drang/idl/tmbidlV8/sandboxes/nb/N7538.dat', $
       '/mnt/drang/idl/tmbidlV8/sandboxes/nb/M16.dat']

;
for loop=0,4 do begin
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
print,'number of non He data points is ',kount
;
; filter by dN and generate average and sigma
; for each dN weighted by integration time
;
;
for i=0,13 do begin ; loop through all Delta N's
      src=data.source  & trans=data.trans & dn=data.dn
      tpk=data.tpk     & sigtpk=data.sigtpk
      fwhm=data.fwhm   & sigfwhm=data.sigfwhm
      tintg=data.tintg & epoch=data.epoch
;
      order=i+1
      idx=where(dn eq order)
      n=n_elements(idx) & dn=dn[idx]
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
;------------- Use this if you don't want to connect lines between 'gaps'
;      if (i eq 9) or $
;         (src[i] eq 'M16' and i eq 11) or $
;         (src[i] eq 'M16' and i eq 13) then begin
;         lte[i]=!Values.F_NAN & siglte[i]=!Values.F_NAN
;      endif
;--------------
      
         ;
; print out results
;      
      for j=0,n-1 do begin
;      print,src[j],trans[j],dn[j],tim[j],t[j],sigt[j], $
;               wid[j],sigwid[j],ew,sigew,format=fmt0
              
      endfor ; j loop
;print
endfor ; i loop
;

trueLTEratio = [1.00000,0.27399,0.12608,0.07432,0.04749,0.03370,0.02438, $
           0.01925,0.01531,0.01238,0.01012,0.00847,0.00721,0.00624]


ewalpha=lte[0] & sigalpha=siglte[0]
rto=lte/ewalpha
ralpha=sigalpha/ewalpha
rdn=siglte/lte
sigratio=rto*sqrt(ralpha^2 + rdn^2)

ratio = rto / trueLTEratio
ratio = ratio[1:*]
;
msg0='3-Helium PNe Sample RRL LTE Line Ratio Test'
msg1='Source   dN    EW    sigEW  Ratio  sigR  Xval'
msg2='            mK km/s mK km/s        10^3'
print,msg0 & print,msg1 & print,msg2
;
; Print header to file only once...
;
 
;
npts=n_elements(lte)
x=xval+xoff[loop]
x = x[1:*]
fmt='(a-8,i2,1x,f8.2,1x,f5.2,3x,f5.3,1x,f5.3,1x,f4.2)'
for i=0,npts-2 do begin
   print,src[j],xval[i],lte[i],siglte[i],$
         ratio[i],1.e3*sigratio[i],x[i],format=fmt
endfor   
;
; plot ratio vs dN
;
;if Keyword_Set(ps) or Keyword_Set(eps) then begin
   size=2.0 & thick=2.0
;  define symbols: circle, triangle,square,& diamond
   case loop of
      0: syms,1,1.5,1  ; S206
      1: syms,2,2.0,1  ; S209
      2: syms,3,1.5,1  ; G29.9
      3: syms,4,2.0,1  ; N7538
      4: syms,7,0.1,1  ; M16
   endcase
;

   
   case loop of
      0:begin
        remove,[8],ratio,sigratio,x
        plot,x,ratio,psym=8,xtitle=xtitle,ytitle=ytitle, $

             xrange=[1,15], yrange=[0.1,1.6],/xstyle,/ystyle, $
             title=title,subtitle=subtitle, $
             charsize=size,charthick=thick
        oploterror,x,ratio,sigratio,psym=-3, linestyle=loop
     end

      4:begin
         remove,[8,10,12],ratio,sigratio,x
          oplot,x,ratio,psym=7,symsize=1.5
        oploterror,x,ratio,sigratio,psym=-3, linestyle=loop
        end
         
      else:begin
         remove,[8],ratio,sigratio,x
        oplot,x,ratio,psym=8
        oploterror,x,ratio,sigratio,psym=-3, linestyle = loop
     end


endcase
   hline,1,/no_value,color=!black

;
; Make the Legend
;            
;
   
   items=['S206','S209','G29.9','NGC 7538', 'M16']
   sym=[16,17,15,14,7] & symsize=[1.2,1.4,1.0,1.4,1.5]
   linst=[0,1,2,3,4]
   al_legend,items,symsize=symsize, $
             /norm, pos=[0.2,0.35], $
             charsize=2.0,charthick=2.0,spacing=2.5, $
             margin=1,box=0

   al_legend,linestyle = linst, pos = [0.15,0.35], /norm, box=0, $
             linsize = 0.1, spacing = 2.5, margin = 1, psym=-sym, $
             charsize = 0.5, symsize = symsize
;
;
;endif
endfor                          ; end of LOOP 
;
;
If Keyword_Set(ps) or Keyword_Set(eps) then printoff
;printoff
;
return
end
