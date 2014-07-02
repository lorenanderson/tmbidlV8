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
; 
;
;
; V5.1 December 2007            
;-
pro get_source,source,ra,dec
;
on_error,2
compile_opt idl2
;
if n_params() eq 0 then begin
             print,'Search Continuum Source Catalog for RA/DEC'
             print,'---------------------------------------------'
             print,'Syntax: get_source,SOURCE,ra,dec
             print,'---------------------------------------------'
             print,'MISSING INPUT SOURCE NAME STRING!'
             return
             endif
;
catalog='/idl/idl/data/continuum/catalog'
openr,lun,catalog,/get_lun  
;
a=' '
hdr1=' ' & hdr2=' ' & hdr3=' '  & hdr4=' '  ;  file starts with 3 header lines
readf,loglun,hdr1 & readf,loglun,hdr2 & readf,loglun,hdr3 & 
;
source=strtrim(source,2)
ra=0.0d & dec=0.0d
;
while not eof(loglun) do begin
      readf,lun,a
      xa=strsplit(a,' ',count=cols,/extract)
      src=xa[0]  &  src=strtrim(source,2)            
      if src eq source then begin
         rah=double(xa[1])   & ram=double(xa[2])  & ras=double(xa[3])
         decd=double(xa[4])  & decm=double(xa[5]) & decs=double(xa[6]) 
         ra =ten(rah,ram,ras) &  dec=ten(decd,decm,decs) 
         epoch=xa[7] &  epoch=strtrim(epoch,2)
         if epoch eq 'B1950' then begin
            jprecess,ra,dec,ra_2000,dec_2000
            ra=ra_2000 & dec=dec_2000
         endif
         goto,egress
      endif
endwhile
;
print,source+' is not in Continuum Catalog '+catalog
;
egress:
print,source+' '+epoch,ra,dec
;
free_lun,lun
return
end


