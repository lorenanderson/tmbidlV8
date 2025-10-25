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
read, PN, prompt = 'Type in the name of the Plenetary Nebula number:'
;
PNpath = 'N'+PN
fpath = '/mnt/drang/idl/tmbidlV8/sandboxes/nb/'+PNpath+'.dat'
fname = '/home/bania/papers/he3/pne/pnefigs/yptpkN'+PN
;
!deja_vu=0
color=!red
case !clr of
             1: clr = color
          else: clr = !d.name eq 'PS' ? !black : !white
endcase

data=' '
;
read_table,fpath,data=data,/silent
; ps keyword has to be after read_table, in case there was a problem with .dat file
if Keyword_Set(ps) then begin & fname = fname & printon,fname & endif

kount = n_elements(data)
print, 'number of data points is ', kount
;
trans=data.trans
tpk=data.tpk
sigtpk=data.sigtpk
fwhm=data.fwhm
sigfwhm=data.sigfwhm
epoch=data.epoch
dn=data.dn
;
yplus = []
sigyplus = []
tqn = []
the = []
sigthe = []
kkount = -1
grand1 = []
tr = trans
dnnew = []
;
;Removing strings to get transition quantum number
for i=0, kount-1 do begin
   if strmid(trans[i],0,1) eq 'H' then begin
      tr[i] = strmid(trans[i],1,3)
   endif

   if strmid(trans[i],0,2) eq 'He' then begin
      tr[i] = strmid(trans[i],2,3)
   endif
endfor
;
for i=0, kount-2 do begin
   ;check that adjacent data are from H and He
   if strmid(trans[i],0,1) eq 'H' and strmid(trans[i+1],0,2) eq 'He' then begin
      ; check that the epoch is the same
      if epoch[i] eq epoch[i+1] then begin
         ; calculate yplus
         AH = 1.06 * tpk[i] * fwhm[i]
         AHe = 1.06 * tpk[i+1] * fwhm[i+1]
         yplusi = AHe / AH        
         ; error calculation
         error =  (yplusi) * sqrt((sigtpk[i]/tpk[i])^2+(sigfwhm[i]/fwhm[i])^2+(sigtpk[i+1]/tpk[i+1])^2+(sigfwhm[i+1]/fwhm[i+1])^2)
;
;        record Tpk and errTpk for He RRL          
         thei = tpk[i+1] & sigthei = sigtpk[i+1]
         ; keep track of dN for to use for symbols later.
         dnnew = [dnnew, dn[i]]
;
         kkount += 1
         ;count how many of y+ have GRAND epoch, to draw hline later
         ;this was writted to plot grand data as red. Can be written better
         if epoch[i] eq 'GRAND' then grand1=[grand1, kkount]
         ;add calculated values into array
         yplus = [yplus, yplusi]
         sigyplus = [sigyplus, error]
         tqn = [tqn, tr[i]] 
         the = [the, thei]
         sigthe = [sigthe, sigthei] 
      endif
   endif   
endfor
;
ypl = textoidl('y^+_4')
xtitle = textoidl('T_{pk}')+'(He) [K]'
ytitle = ypl
subtitle = ''
size = 2.5 & thick = 2.0
;
plot,the,yplus,xrange=[0.,15.0],yrange=[0.,.20],/xstyle,/ystyle, $
     psym=3,xtitle=xtitle,ytitle=ytitle,subtitle=subtitle, $
     charsize=size,charthick=thick
;errplot,the,yplus-sigyplus,yplus+sigyplus,thick=thick
oploterror,the,yplus,sigthe,sigyplus,thick=thick
;
;overplot to have custom symbols
tr4 = 0
for i=0, n_elements(dnnew)-1 do begin
   if dnnew[i] eq 1 then syms,1,1.8,1
   if dnnew[i] eq 2 then syms,2,2.7,1
   if dnnew[i] eq 3 then syms,3,1.8,1
   if dnnew[i] eq 4 then syms,4,2.5,1
   if dnnew[i] eq 4 then tr4+=1
   oplot,[the[i]],[yplus[i]],psym=8
endfor
;
;to set up hline. Can be improved
grndyplus = []
for i = 0, n_elements(grand1)-1 do begin
   grndyplus = [grndyplus, yplus[grand1[i]]]
endfor
;
;set up mean value to draw horizontal line
if n_elements(grand1) eq 0 then grdmean = mean([yplus[0],yplus[1]])
if n_elements(grand1) ne 0 then grdmean = mean(grndyplus)
; Draw horizontal line. Black color if PS.
if Keyword_Set(ps) then hline, grdmean,/no,color=!black $
                   else hline, grdmean,/no,color=!white
xyouts,0.15,0.75,'NGC '+ PN, /normal,charsize=size,charthick=thick
;
;create legend
del = textoidl('\Delta')
al = textoidl('\alpha')
bt = textoidl('\beta')
gm = textoidl('\gamma')
dl = textoidl('\delta')
one = del+'N=1 '+al
two = del+'N=2 '+bt
three = del+'N=3 '+gm
four= del+'N=4 '+dl

;linestyle=-99 is supposed to make text left-justified, but it is not working
;using /left instead of /right and aligning the box manually
if tr4 ne 0 then begin
al_legend,[one,two,three,four], psym=[16,17,15,14],/left, $
          pos=[12.,0.19], chars = 2.0, spacing = 2.5, margin = 0.5, $
          charth = 2.0,box=0,  symsize = [1.7,1.9,1.5,1.9]
endif
if tr4 eq 0 then begin
   al_legend,[one,two,three], psym=[16,17,15],/left, $
          pos=[12.,0.19], chars = 2, spacing = 2.5, margin = 0.5, $
          charth = 2,box=0,  symsize = [1.7,1.9,1.5]
endif

;Here is the only way to align left side AND have symbols on the right side...
;al_legend,[one],thick =3,psym=[16], pos=[158.97,0.19], chars=2, spacing=2.5, $
;         margin = 0.5, charth =2, box =0, symsize = 1.2, /right
;al_legend,[two],thick =3,psym=[17], pos=[158.8,0.18], chars=2, spacing=2.5, $
;         margin = 0.5, charth =2, box =0, symsize = 1.4, /right
;al_legend,[three],thick =3,psym=[15], pos=[158.5,0.17], chars=2, spacing=2.5, $
;          margin = 0.5, charth =2, box =0, symsize = 1.1, /right
;test if there are more than 3 symbols
;if tr4 ne 0 then al_legend,[four],thick =3,psym=[14], pos=[158.68,0.16], $
;                           chars=2, spacing=2.5, margin=0.5, charth=2, $
;                           box=0, symsize=1.4, /right
if Keyword_Set(ps) then printoff

return
end
