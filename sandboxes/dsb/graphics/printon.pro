;+
; NAME:
;       PRINTON
;
;       ===================================================================
;       Syntax: printon, fully_qualified_file_name, eps_flag, portrait_flag
;       ===================================================================
;
;   printon   Open a PostScript printfile named FNAME. 
;   -------   If FNAME omitted, default is 'tmbidl.ps' in 
;             directory !plot_file
;
;             At BU this plot lives at: /idl/idl/figs/tmbidl.ps
;
;   keywords:  /eps      generates encapsulated .eps file
;              /portrait invoked Portrait mode plot
;                        TMBIDL default is Landscape
;
; V5.0 July 2007
; V6.1 18mar2010 tmb trying to make PS useful to TMBIDL
;      03aug2010 tmb modified to do either .ps or .eps output
;                    fixed but in CLR/BW treatment
;      10aug2010 tmb added portrait mode keyword 
;
;
;+
pro printon,fname,eps=eps,portrait=portrait
;
on_error,2
compile_opt idl2
@CT_IN
;
if ~Keyword_Set(fname) then fname='tmbidl'
if ~Keyword_Set(eps) then ext='ps' else ext='eps'
;
fname=strtrim(fname,2)
fdecomp,!plot_file,disk,dir,name,old_ext  ; find out where plots go
psfilename = disk+dir+fname+'.'+ext       ; put fname into full file name
!plot_file=psfilename                     ; store this name in !plot_file
;
if !flag then print,'Output going to PostScript file named ',psfilename
;
;pson,filename=psfilename,landscape=1      ; open PS file psfilename                    
;
; alas we have not been consistent as to how we deal with CLR/BW in
; generating plot stuff...
;
;
case 1 of 
      (!clr eq 0 and ext eq 'ps'): if ~Keyword_Set(portrait) $
                                      then psopen,psfilename,/landscape,/color $ ; BW .ps
                                      else psopen,psfilename,/color ; BW .ps
      (!clr eq 1 and ext eq 'ps'): if ~Keyword_Set(portrait) $ 
                                      then psopen,psfilename,/landscape,/color $ ; color .ps
                                      else psopen,psfilename,/color   ; color .ps
      (!clr eq 0 and ext eq 'eps'): if ~Keyword_Set(portrait) $ 
                                      then psopen,psfilename,/landscape,/color,/encap $; BW .eps
                                      else psopen,psfilename,/color,/encap ; BW .eps
      (!clr eq 1 and ext eq 'eps'): if ~Keyword_Set(portrait) $ 
                                      then psopen,psfilename,/landscape,/color,/encap $; color .eps
                                      else psopen,psfilename,/color,/encap ; color .eps
       else: print,!clr,ext,"what is going on?"
endcase
;
return
end
