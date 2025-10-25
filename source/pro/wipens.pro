pro wipens,ns_start,ns_stop,help=help,force=force
;+
; NAME:
;       WIPENS
;
;            =========================================
;            Syntax: wipens,ns_start,ns_stop,help=help
;            =========================================
;
;   wipens  Wipes out an existing NSAVE slot by storing
;   ------  a blank record.  Does this for the range
;           ns_start,ns_stop or for a single ns_start
;                                   
;   Keywords
;            /help  - if set gives help
;            /force - if set turns off NS write protectin
;                     WARNING! This OVERRIDE of the NSAVE
;                     protection will KILL any data stored
;                     so use with care...
;
;-
; MODIFICATION HISTORY:
; V5.1  10 Feb 2008 TMB 
; V7.0 03may2013 tvw - added /help, !debug
; V8.0 16aug2019 tmb - added WARNING to help text 
;
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2
if keyword_set(help) then begin & get_help,'wipens' & return & endif
;
npar=n_params()
copy,0,15        ; store the existing data
!b[0]=!blkrec
;
case npar of
          0: begin
             get_help,'wipens'
             return
             end
          1: putns,ns_start,/erase  ; wipe a single NSAVE slot
          2: for i=ns_start,ns_stop do begin
                   putns,i,/erase
             endfor
       else: begin 
             get_help,'wipens'
             return
             end
endcase
;
copy,15,0        ; replace the existing data
;
return
end
