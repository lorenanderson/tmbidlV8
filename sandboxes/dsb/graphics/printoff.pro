;+
; NAME:
;       PRINTOFF
;
;            ============================
;            Syntax: printoff, print_flag
;            ============================
;
;   printoff   Closes the postscript plot file !plt_file
;   --------
;              Syntax: printoff,prt=prt
;              ========================
;              prt=1 prints this file to a postscript device.
;
;              Searches for env variable PSPRINTER, else uses 
;              PSprinter = 'ops4050'  -> GBT control room 
;
;              Use SETPRINTER to change printer assignments. 
;
; V5.0 July 2007
; V6.1 18 mar 2010 tmb  try to make TMBIDL PS seamless
;      02 aug 2010 tmb  nudge /prt parameter to new, better IDL coding style
;
;-
pro printoff,prt=prt
;
On_error,2                                      ; Return to caller
compile_opt idl2
;
;psoff                     ; Close file if PS device  -- restore to
;                                                        previous device 
psclose
;
if Keyword_Set(prt) then begin
;
   file=!plot_file
   psfile = findfile(file,count=nfound)
   if nfound EQ 0 then message,'Unable to find postscript file ' + file
;
   PSprinter = getenv('PSPRINTER')
   if (PSprinter eq '') then begin
       PSprinter = 'ops4050'
   endIF
   st = 'lpr -P '+PSprinter + ' ' + file      ; Print file (UNIX command).
       print,' $ '+st
   spawn,st
endif
;
;clr        ; toggle back to Xwin graphics annotation -- color
;
@CT_OUT
;
return
end



