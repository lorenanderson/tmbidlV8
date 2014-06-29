;+
; NAME:
;       get_source
;
;            ================================
;            Syntax: get_source,SOURCE,ra,dec
;            ================================
;
;   get_source  Search the Continuum Source Catalog (CSC) for
;   ----------  input SOURCE name. Returns the CSC source RA/DEC
;               position.  Converts to J2000 if CSC has B1950.
;               Only J2000 and B1950 epochs allowed in CSC. 
;
;
; V5.1 December 2007            
;-
pro get_source,source,ra,dec
;
on_error,2
compile_opt idl2
on_ioerror,end_of_file
;
if n_params() eq 0 then begin
             print,'Search Continuum Source Catalog for RA/DEC'
             print,'--------------------------------'
             print,'Syntax: get_source,SOURCE,ra,dec
             print,'--------------------------------'
             print,'MISSING INPUT SOURCE NAME STRING!'
             return
             endif
;
catalog='/idl/idl/data/continuum/source_catalog'
openr,lun,catalog,/get_lun  
;
a=' '
hdr1=' ' & hdr2=' ' & hdr3=' '  & hdr4=' '  ;  file starts with 3 header lines
readf,lun,hdr1 & readf,lun,hdr2 & readf,lun,hdr3 & 
;
source=strtrim(source,2) 
catsource='NO MATCH!'
src=' ' & epoch=' ' & ra=0.0d & dec=0.0d
;
while not eof(lun)  do begin
      readf,lun,a
      xa=strsplit(a,' ',count=cols,/extract)
      src=xa[0]  &  src=strtrim(src,2)         
      if source eq src then begin
         catsource=src
         rah=double(xa[1])   & ram=double(xa[2])  & ras=double(xa[3])
         decd=double(xa[4])  & decm=double(xa[5]) & decs=double(xa[6]) 
;  RA/DEC in *degrees*
         ra =15.d*ten(rah,ram,ras) &  dec=ten(decd,decm,decs) 
         epoch=xa[7] &  epoch=strtrim(epoch,2)
         if epoch eq 'B1950' then begin
            jprecess,ra,dec,ra_2000,dec_2000
            ra=ra_2000 & dec=dec_2000 & epoch='J2000'
        endif
      endif
endwhile
;
end_of_file:
if catsource ne 'NO MATCH!' then goto,egress
if not !batch then $
   print,catsource+' '+source+' is not in Continuum Source Catalog '+catalog
goto,out
;
egress:
if not !batch then print,catsource+' '+epoch,ra,dec
;
out:
;
free_lun,lun
return
end



