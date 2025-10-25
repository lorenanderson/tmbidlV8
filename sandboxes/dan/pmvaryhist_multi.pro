pro pmvaryhist_multi,rahist=rahist,dechist=dechist,radhist=radhist,$
           v2d=v2d,v3d=v3d,av=av,v_avg=v_avg,kms=kms,notitle=notitle,$
           all=all,cp=cp,help=help,ps=ps
;+
; NAME: PMVARYHIST_MULTI
;       
;        =============================================================
;        Syntax:pmvaryhist_multi,rahist=rahist,dechist=dechist,radhist=radhist,$
;               v3d=v3d,v2d=v2d,av=av,kms=kms,notitle=notitle,$
;               help=help,ps=ps
;        =============================================================
;
;   pmvaryhist_multi   make histogram of proper motions for OB stars 
;   -------
;
;
;   KEYWORDS: rahist - histogram of pmra
;            dechist - histogram of pmdec
;                kms - with rahist of dechist,plot in km/s  
;            radhist - histogram of vrad (using vmid)
;              v_avg - for radial velocities, use Vavg instead of Vmid
;                 av - subtract the average for radhist
;                v3d - histogram of 3d space velocity
;                v2d - histogram of 2d proper motion velocity  
;            notitle - don't include title on histogram  
;               help - gives this help
;                 ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 18 July 2017 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'pmvaryhist_multi' & return & endif 
;
if Keyword_Set(ps) then printon
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
oldplthdr=!plthdr
hdroff
;
;
;
;
; Set up the system to show multiple plots
oldpmulti=!p.multi
oldpos=!p.position
olderase=!p.noerase
ptop1=[0.080,0.540,0.340,0.900]
ptop2=[0.385,0.540,0.645,0.900]
ptop3=[0.690,0.540,0.950,0.900]
pbot1=[0.080,0.100,0.340,0.460]
pbot2=[0.385,0.100,0.645,0.460]
pbot3=[0.690,0.100,0.950,0.460]
ppositions=[[ptop1],[ptop2],[ptop3],[pbot1],[pbot2],[pbot3]]
!p.multi=[0,3,2]
!p.noerase=1
;
;
ages =[3,2,1,1,2,3]
pasts=[0,0,0,1,1,1]
titles=['t = -3 Myr','t = -2 Myr','t = -1 Myr',$
        't = +1 Myr','t = +2 Myr','t = +3 Myr']
;
for i=0,5 do begin
   !p.position=ppositions[i*4:i*4+3]
   age=ages[i]
   past=pasts[i]
   pmvaryhist,age=age,past=past,title=titles[i],$
              cp=keyword_set(cp)
endfor
;   
;
;   
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
!p.multi=oldpmulti
!p.position=oldpos
!p.noerase=olderase
;
;
return
end
