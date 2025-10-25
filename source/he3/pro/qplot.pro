pro qplot,help=help,ps=ps,eps=eps,xrange=xrange,xmax=xmax
;+
; NAME:
;       QPLOT
;
; =============================================================
; Syntax: qplot,help=help,ps=ps,eps=eps,xrange=xrange,xmax=xmax
; =============================================================
;
;   qplot  plots Q factor vs tintg 
;   -----  
;             

;   KEYWORDS:
;             /help  if set returns Command Syntax
;            /xrange sets xrange of plot. needs [chmin,chmax]
;             /xmax  sets max xvalue for mean/sigma calculation
;                    as well as the linear fit to the data.
;             /ps     creates .ps file
;             /eps    creates .eps file
;                     *cannot* simultaneously invoke both \eps and \ps  
  ;-
; MODIFICATION HISTORY:
;  7sep2020  TMB
; 14oct2020  tmb found Q bug. hacked this plot see below
; 15oct2020  tmb added Q for perfect ACS performance 
;-
;
on_error,2        ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if Keyword_Set(help) then begin & get_help,'qplot' & return & endif
if Keyword_Set(ps) and Keyword_Set(eps) then begin
   print,('ERROR ! : Cannot simultaneously invoke \ps and \eps')
   get_help,'qplot' & return & endif 
;
;  fname is output file for writing... 
;
fname='/home/bania/papers/he3/pne/data/qradiom.dat'
pname='/home/bania/papers/he3/pne/pnefigs/qplot'
;
list=['NGC3242','NGC6543','NGC6826','NGC7009','Composi']
;
if Keyword_Set(ps) then printon,pname
;printon,pname
if Keyword_Set(eps) then begin &
   printon,pname,/eps & title='' & subtitle='' & endif 
;
color=!white
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' or !d.name eq 'EPS' ? !black : !white
endcase
;
symsize=[0.9,1.4,1.0,1.4,0.9]
color=[!white,!red,!blue,!purple,!orange]
if !d.name eq 'PS' or !d.name eq 'EPS' then $
   color=[!black,!red,!blue,!purple,!orange]
; loop through the sources
;
qbar=0. & kount=0. 
lmax=4
for loop=0,lmax do begin
    source=list[loop]
;
    case loop of
      0: syms,1,1.0,1  ; N3242
      1: syms,2,1.0,1  ; N6543
      2: syms,3,1.0,1  ; N6826
      3: syms,4,1.0,1  ; N7009
   else: syms,1,1.0,1  ; Composite
   endcase
;
data=' '
read_table,fname,data=data,/silent
;
xtitle='Integration Time [hr]'
ytitle='Q'
size=2.0 & thick=2.0
;
src=data.source & src=strtrim(src,2) 
tintg=data.tintg
;
; Q factor correction kor=0.02280
;
kor=0.02280
q=kor*data.q
qbar=qbar+total(q) & kount=kount+float(n_elements(q))
;
idx=where(src eq source)
tt=tintg[idx]
qq=q[idx]
;
xrange=[0,350]
if lmax eq 4 then xrange=[0,400]
;if lmax eq 4 then xrange=[0,325]
if KeyWord_set (xrange) then xrange=xrange
;
case loop of 
;
     0:begin
       plot,tt,qq,psym=8,xtitle=xtitle,ytitle=ytitle, $
            xrange=xrange,yrange=[0.,5.],/xstyle,/ystyle, $
            thick=thick,charsize=size,symsize=symsize[loop], $
            color=color[loop]
       end
  else:begin
       oplot,tt,qq,psym=8,symsize=symsize[loop],color=color[loop]
      end
endcase
;
size=2.0 & thick=2.0
clr=!d.name eq 'PS' or !d.name eq 'EPS' ? !black : !white
tag,'NGC 3242',0.80,0.75,size=size,thick=thick,color=clr
tag,'NGC 6543',0.80,0.72,size=size,thick=thick,color=clr
tag,'NGC 6826',0.80,0.69,size=size,thick=thick,color=clr
tag,'NGC 7009',0.80,0.66,size=size,thick=thick,color=clr
tag,'Composite',0.80,0.63,size=size,thick=thick,color=clr
;hline,75.,/no,color=clr
;
    case loop of
      0: syms,1,1.5,1  ; N3242
      1: syms,2,2.5,1  ; N6543
      2: syms,3,2.0,1  ; N6826
      3: syms,4,2.0,1  ; N7009
   else: syms,1,1.5,1  ; Composite
   endcase
;
ypos= 0.757 - float(loop)*0.03
plots,0.785,ypos,/norm,psym=8,color=color[loop]
;
endfor ; end loop
;
qbar=qbar/kount
print,'<Q> = ',qbar,format='(a,f5.1)'
print 
hline,qbar,/no,color=clr
;
; plot perfect ACS performance
;
;Qacs=1.123
;xmin = !x.crange[0] & xmax = !x.crange[1]
;plots,xmin,Qacs
;plots,xmax,Qacs,linestyle=2,/continue
;
idx=where(tintg lt 360.)
q=q[idx] & tintg=tintg[idx]
;
qbar=mean(q) & qsig=stddev(q) & npts=n_elements(q)
print,'<Q> = ',qbar,' +/- ',qsig,' npts = ',npts, $
      format='(a,f5.1,a,f5.1,a,i4)'
print
;
tidx=sort(tintg) & time=tintg[tidx] & qt=q[tidx]
;
for k=0,npts-1 do begin & print,time[k],qt[k] & endfor 
;
; now do simple linear fit to these data
line=linfit(time,qt,sigma=fitsig,yfit=fity)
print
print, line
print, fitsig
print
;
for k=0,npts-1 do begin & print,time[k],fity[k] & endfor 
;
If Keyword_Set(ps) or Keyword_Set(eps) then printoff
;
return
end
