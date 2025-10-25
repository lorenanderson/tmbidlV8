pro lterat,help=help,ps=ps
;+
; NAME: LTERAT
;       
;
; ====================================================================
; Syntax: lterat,help=help,ps=ps
; ====================================================================
;
; lterat  calculates equivalent width of RRL transition dN 
;   ---   W=Tpk*FWHM [mK km/sec] 
;         currently this data file is hardwired
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file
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
if Keyword_Set(help) then begin & get_help,'lterat' & return & endif 
;
   ;--------------
   pname='/mnt/drang/idl/tmbidlV8/sandboxes/nb/LTEyfwhmG29_9'
   ;---------------
  
;
if Keyword_Set(ps) then printon,pname

color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
;
lte=fltarr(14) & siglte=fltarr(14) 
ratio=fltarr(14) & sigratio=fltarr(14)
;
;
fwhmX = fltarr(14) & sigfwhmX = fltarr(14)
xval=findgen(14)+1.
;----------------
fname='/mnt/drang/idl/tmbidlV8/sandboxes/nb/G29_9.dat'          
;----------------
data=' '
;
read_table,fname,data=data,/silent
;
; eliminate the He RRL measurments
;
trans=data.trans
idx=where(strmid(trans,0,2) ne 'He' and strmid(trans,0,1) ne 'C')
;

kount=n_elements(data[idx])
print,'number of non He data points is ',kount
;

idy = where(strmid(trans,0,1) ne 'C')
datay=data[idy]
dataz=data[idy]
data=data[idx]


tpkyyy=[] & fwhmyyy=[]
tpkzzz=[] & fwhmzzz=[]


; filter by dN and generate average and sigma
; for each dN weighted by integration time
;
;
sigtbaryyy=[]
sigwidbaryyy=[]
sigtbarzzz=[]
sigwidbarzzz=[]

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

; Can be improved A LOT. But if it works, it works :)
; setup H data for yplus
     
      transy=datay.trans
      dny = datay.dn
      tpky=datay.tpk      & sigtpky=datay.sigtpk
      fwhmy=datay.fwhm    & sigfwhmy=datay.sigfwhm 
      tintgy=datay.tintg
      idy=where(strmid(transy,0,1) eq 'H' and strmid(transy,0,2) ne 'He' and dny eq order)
      
      transy=transy[idy]
      dny=dny[idy]
      ty=tpky[idy]       & sigty=sigtpky[idy]
      widy=fwhmy[idy]    & sigwidy=sigfwhmy[idy]
      timy=tintgy[idy]

      sumtimey=total(timy)
      ay=timy/sumtimey
      tpkyyy=[tpkyyy,total(ay*ty)]
      fwhmyyy=[fwhmyyy,total(ay*widy)]
;----
      sigtbary=  sqrt(total((ay*sigty)^2))
      sigtbaryyy=[sigtbaryyy,sigtbary]
      sigwidbary=sqrt(total((ay*sigwidy)^2))
      sigwidbaryyy=[sigwidbaryyy,sigwidbary]
;
;      ewy=tbary*widbary
;      rtbary=(sigtbary/tbary) & rwidbary=(sigwidbary/widbary)
;      sigewy=ewy*sqrt(rtbary^2 + rwidbary^2)
;
;      fwhmX[i] = widbar & sigfwhmX[i] = sigwidbar
;      lte[i]=ew & siglte[i]=sigew



; setup He data for yplus
      
      transz=dataz.trans
;      print,transz
      dnz = dataz.dn
      tpkz=dataz.tpk    & sigtpkz=dataz.sigtpk
      fwhmz=dataz.fwhm  & sigfwhmz=dataz.sigfwhm
      tintgz=dataz.tintg
      idz=where(strmid(transz,0,2) eq 'He' and dnz eq order)
      if idz eq [-1] then goto, jump1
      transz=transz[idz]
                                ;print,transz
;      print,idz
      dnz=dnz[idz]
      tz=tpkz[idz]      & sigtz=sigtpkz[idz]
      widz=fwhmz[idz]   & sigwidz=sigfwhmz[idz]
      timz=tintgz[idz]

      sumtimez=total(timz)
      az=timz/sumtimez
      tpkzzz=[tpkzzz,total(az*tz)]
      fwhmzzz=[fwhmzzz,total(az*widz)]

      sigtbarz=  sqrt(total((az*sigtz)^2))
      sigtbarzzz=[sigtbarzzz,sigtbarz]
      sigwidbarz=sqrt(total((az*sigwidz)^2))
      sigwidbarzzz=[sigwidbarzzz,sigwidbarz]
      

;
; calculate equivalent width and its error
; weighted by integration time       
;
      jump1:
      sumtime=total(tim)
      a=tim/sumtime ; normalize weighting factors 
      tbar=total(a*t) & widbar=total(a*wid)

      sigtbar=  sqrt(total((a*sigt)^2))
      sigwidbar=sqrt(total((a*sigwid)^2))
;
      ew=tbar*widbar
      rtbar=(sigtbar/tbar) & rwidbar=(sigwidbar/widbar)
      sigew=ew*sqrt(rtbar^2 + rwidbar^2)
;
      fwhmX[i] = widbar & sigfwhmX[i] = sigwidbar
      lte[i]=ew & siglte[i]=sigew
;

endfor ; i loop
;
; This loop can be avoided. Just work with whole arrays
yplus=[]
sigyplus=[]
for i=0, n_elements(fwhmzzz)-1 do begin
   AH = 1.06 * tpkyyy[i] * fwhmyyy[i]
   AHe = 1.06 * tpkzzz[i] * fwhmzzz[i]
   yplusi = AHe / AH
   yplus = [yplus, yplusi]
   error =  (yplusi) * sqrt((sigtbaryyy[i]/tpkyyy[i])^2+(sigwidbaryyy[i]/fwhmyyy[i])^2+(sigtbarzzz[i]/tpkzzz[i])^2+(sigwidbarzzz[i]/fwhmzzz[i])^2)
   sigyplus=[sigyplus,error]
endfor

;print,yplus
;print,'test'
;print,sigyplus


trueLTEratio = [1.00000,0.27399,0.12608,0.07432,0.04749,0.03370,0.02438, $
           0.01925,0.01531,0.01238,0.01012,0.00847,0.00721,0.00624]


ewalpha=lte[0] & sigalpha=siglte[0]
rto=lte/ewalpha
ralpha=sigalpha/ewalpha
rdn=siglte/lte
sigratio=rto*sqrt(ralpha^2 + rdn^2)

ratio = rto / trueLTEratio
ratio = ratio[1:*]
ratio = ratio-1

sigratio = sigratio / trueLTEratio
sigratio = sigratio[1:*]


;
 
;
x1=xval
x2=xval

size=2.0 & thick=2.0

syms,1,1.7,1 


;
 Delta=textoidl('\Delta') & sdn=Delta+'N'
   
; LTE plot (top)
   xtitle='Change in Principle Quantum Number, ' +sdn
   ytitle='(Observed / LTE) - 1'
   x1 = x1[1:*]

   remove,[8],ratio,sigratio,x1
;  (M16)
;  remove,[8,10,12],ratio,sigratio,x1
;   !P.Multi = [0, 3, 1]         ; doesn't work
        
        plot,x1,ratio,psym=-8,ytitle=ytitle, xtitle='', $

             xrange=[0.5,14.5], yrange=[-0.9,0.6],/xstyle,/ystyle, $
             charsize=2.0,charthick=2.0, linestyle=0, $
             Position=[0.10, 0.69, 0.90, 0.96], xtickformat="(A1)" 
        hline,0,/no_value,color=!black

        oploterror,x1,ratio,(sigratio*1.5), psym=3

; plot 2
ypl = textoidl('y^+_4')
ytitle = ypl
plot,x2,yplus,psym=-8,ytitle=ytitle, xtitle='', yrange=[0,0.15],/ystyle, $
     xrange=[0.5,14.5],/xstyle, charsize=2.0,charthick=2.0,linestyle=0, $
     Position=[0.10,0.390,0.9,0.660],/noerase, xtickformat="(A1)"

oploterror,x2,yplus,(sigyplus*1.5),psym=3
;Position=[0.10,0.365,0.9,0.635]
yplusavg=mean(yplus[0:2])
hline,yplusavg,/no_value,color=!black
        
;put plot 3 here

xtitle = 'Change in Principle Quantum Number, '+sdn
ytitle = 'FWHM Width [km/s]'

remove,[9],fwhmX,sigfwhmX,x2
;   (M16)
; remove,[9,11,13],fwhmX,sigfwhmX,x2

     plot,x2,fwhmX,psym=-8,xtitle=xtitle,ytitle=ytitle, $
           xrange = [0.5,14.5], /xstyle, yrange=[15,45], $
          charsize = 2.0, charthick = 2.0, /ystyle, xthick=2.0, $
          ythick=2.0,Position=[0.10, 0.09, 0.90, 0.36], /noerase, $
          linestyle = 0
     oploterror,x2,fwhmX,(sigfwhmX*1.5),psym=3

fwhmavg = mean(fwhmX[0:2])
hline,fwhmavg,/no_value,color=!black
color=!d.name eq 'PS' ? !black : !white

tag,src[0],0.15,0.90,size=size,thick=2.0,color=color
!p.multi=0


If Keyword_Set(ps) then printoff

return
end
