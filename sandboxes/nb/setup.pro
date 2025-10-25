pro setup
;+
; NAME: setup
;       
;
; ====================================================================
; Syntax: setup, help=help
; ====================================================================
;
;   setup     sets up the graphing window for a convenient
;             place to start to annalyze RRLs.
;             Issues following commands: freex, freey, xroll,
;             smov,5 xx, rrlflag,dnmax=15,helium=0,carbon=0
;                 
;
;   KEYWORDS: /help   gives help
;-            
;
;
; MODIFICATION HISTORY:
;
; V8.0 10jun2020 nb
   
  freex
  freey
  xroll
  smov,5
  xx
  rrlflag,dnmax=15,helium=0,carbon=0
end
