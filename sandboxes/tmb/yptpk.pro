pro yptpk,help=help,ps=ps
;+
; NAME: yptpk
;       
;
; ====================================================================
; Syntax: yptpk, help=help, ps=ps
; ====================================================================
;
;   yptpk    plots yp values with error bars vs Tpk for He RRL
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file
;-            
;
;
; MODIFICATION HISTORY:
;
; V8.0 06sep2020 tmb based on yplus.pro by nb/tmb
;      21sep2020 tmb hack for N6543 label placement
;      24sep2020 tmb added color and improved legend 
;
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'yptpk' & return & endif 
;
;
; Prompt user to enter the name of the data file to use.
PN = " "
read, PN, prompt = 'Enter the Planetary Nebula number:'
;
PNpath = 'N'+PN
fpath = '/home/bania/papers/he3/pne/data/'+PNpath+'.dat'
;'/mnt/drang/idl/tmbidlV8/sandboxes/nb/'+PNpath+'.dat'
fname = '/home/bania/papers/he3/pne/pnefigs/yptpkN'+PN
;fname = '/home/bania/papers/he3/pne/pnefigs/testN'+PN
;
!deja_vu=0
color=!red
case !clr of
             1: clr = color
          else: clr = !d.name eq 'PS' ? !black : !white
endcase
;
data=' '
;
read_table,fpath,data=data,/silent
; ps keyword has to be after read_table
; in case there was a problem with .dat file
if Keyword_Set(ps) then begin
   fname = fname & printon,fname
   print,'Making PS plot file = ',fname  
endif
;
; Setup plot annotation
; ==> !!! needs to *after* PS invocation
;
ypl = textoidl('y^+_4')
xtitle = textoidl('T_{pk}')+'(He) [mK]'
ytitle = ypl
subtitle = ''
size = 2.5 & thick = 2.0
color=[!black,!red,!blue,!purple]
clrthree=[!black,!red,!blue]
symsize=[1.8,2.7,1.8,2.7]
;
kount = n_elements(data)
print, 'number of data points is ', kount
;
trans=data.trans
tpk=data.tpk
sigtpk=data.sigtpk
fwhm=data.fwhm
sigfwhm=data.sigfwhm
epoch=data.epoch
dn=fix(data.dn)  ; change to integer 
;
; make j loop for dn transitions = 1 to 4
;
ypbar=0. & kyp=0 ;  for calculating unweighted average yp
;
dnmax=4
if PN eq '6826' or PN eq '7009' then dnmax=3
;
for j=1,dnmax do begin 
;
   idx=where(dn eq j)
   kount=n_elements(idx)
;   if kount eq 0 then goto,flush
;
   t=tpk[idx]  & sigt=sigtpk[idx]
   w=fwhm[idx] & sigw=sigfwhm[idx]
   id=trans[idx] & ep=epoch[idx]
;
   case j of 
          1: syms,1,1.8,1
          2: syms,2,2.7,1
          3: syms,3,1.8,1
       else: syms,4,2.5,1
   endcase
;
yplus = []
sigyplus = []
tqn = []
the = []
sigthe = []
kkount = -1
grand1 = []
tr = trans
;
;Removing strings to get transition quantum number
for i=0, kount-1 do begin
   if strmid(id[i],0,1) eq 'H' then begin
      tr[i] = strmid(id[i],1,3)
   endif
;
   if strmid(id[i],0,2) eq 'He' then begin
      tr[i] = strmid(id[i],2,3)
   endif
endfor
;
for i=0, kount-2 do begin
   ;check that adjacent data are from H and He
   if strmid(id[i],0,1)   eq 'H'  and $
      strmid(id[i+1],0,2) eq 'He' then begin
      ; check that the epoch is the same
      if ep[i] eq ep[i+1] then begin
         ; calculate yplus
         AH = 1.06 * t[i] * w[i]
         AHe = 1.06 * t[i+1] * w[i+1]
         yplusi = AHe / AH        
         ; error calculation
         error=(sigt[i]/t[i])^2+(sigw[i]/w[i])^2
         error=error+(sigt[i+1]/t[i+1])^2+(sigw[i+1]/w[i+1])^2
         error=yplusi*sqrt(error)
;         error =  (yplusi) * sqrt((sigtpk[i]/tpk[i])^2+(sigfwhm[i]/fwhm[i])^2+(sigtpk[i+1]/tpk[i+1])^2+(sigfwhm[i+1]/fwhm[i+1])^2)
;
;        record Tpk and errTpk for He RRL          
         thei = t[i+1] & sigthei = sigt[i+1]
;
         kkount += 1
         ;count how many of y+ have GRAND epoch, to draw hline later
         ;this was writted to plot grand data as red. Can be written better
         if ep[i] eq 'GRAND' then grand1=[grand1, kkount]
         ;add calculated values into array
         yplus = [yplus, yplusi]
         sigyplus = [sigyplus, error]
         tqn = [tqn, tr[i]] 
         the = [the, thei]
         sigthe = [sigthe, sigthei]
         if j lt 4 then begin & ypbar=ypbar+yplusi & kyp=kyp+1 & endif         
      endif
   endif   
endfor
;
xmax=6.0
if PN eq '6543' then xmax=12.0
;
case j-1 of 
    0: begin
       clr=color[j-1]
       if clr eq !black and !d.name eq 'X' then clr=!white
       plot,the,yplus,xrange=[0.,xmax],yrange=[0.,.20], $
            /xstyle,/ystyle,psym=8,color=clr, $
            xtitle=xtitle,ytitle=ytitle,subtitle=subtitle, $
            charsize=size,charthick=thick
       errplot,the,yplus-sigyplus,yplus+sigyplus, $
            thick=thick,color=clr
       end
    else: begin
       clr=color[j-1]
       if clr eq !black and !d.name eq 'X' then clr=!white
       oplot,the,yplus,psym=8,color=color[j-1]
       errplot,the,yplus-sigyplus,yplus+sigyplus, $
             thick=thick,color=clr
       end
endcase
;
; end dn loop with counter j
endfor 
;
; calculate unweighted avg yp using dn < 4 transitions
;
;ypbar=ypbar[0:n_elements(ypbar)-1] ; ???
avyp=ypbar/float(kyp)
; Draw horizontal line. Black color if PS.
if Keyword_Set(ps) then hline,avyp,/no,color=!black $
                   else hline,avyp,/no,color=!white
;
xyouts,0.15,0.75,'NGC '+ PN, /normal,charsize=size,charthick=thick
;
; create legend - filter for 4 vs 3 entries 
;
del = textoidl('\Delta')
al = textoidl('\alpha')
bt = textoidl('\beta')
gm = textoidl('\gamma')
dl = textoidl('\delta')
one = del+'N=1 '+al
two = del+'N=2 '+bt
three = del+'N=3 '+gm
four= del+'N=4 '+dl
;
clr="white"
if clr eq "white" and !d.name eq 'PS' then clr="black"
;
label=[one,two,three,four]
psym=[16,17,15,14]
symsize = [1.7,1.9,1.5,1.9]
color=color
;
print,PN
if PN eq '6826' or PN eq '7009' then begin
   label=[one,two,three]
   psym=[16,17,15]
   symsize = [1.7,1.9,1.5]
   color=clrthree
endif
;
xpos=4.5
if PN eq '6543' then xpos=9.0 
;
al_legend,label,psym=psym,/left,symsize=symsize, $
          pos=[xpos,0.19], chars = 2.0, spacing = 2.5, margin = 0.5, $
          colors=color, textcolors=clr, $
          charth = 2.0,box=0  
;  
if Keyword_Set(ps) then printoff

return
end
