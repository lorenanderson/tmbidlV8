pro transns,ns1,ns2,nscopyno,help=help
;+
; NAME:
;       TRANSNS
;
;       ========================================================
;       Syntax: transns,nsave1,nsave2,nscopyno,help=help
;       ========================================================
;
;   transns  Copies NSAVES from one file to another.
;   -------
;            NSAVE slots from ns1 to ns2 in ORIGIN_FILE
;            are copied to DESTINATION_FILE starting at
;            NSAVE slot number nscopyno
;
;    =====> These files MUST be ATTACHed !!! <=========
;
;           ATTACH the ORIGIN_FILE to OFFLINE file and open it
;           --------------------------------------------------
;           ATTACH the DESTINATION_FILE to NSAVE file
;           -----------------------------------------  
;
;    =====> Will prompt concerning overwrite
;
;-
; V7.0 03may2013 tvw - added /help, !debug
; V8.0 22jul2019 tmb - rewrote the documentation to make it lucid
;
;-
on_error,!debug ? 0 : 2
;
if (n_params() lt 3) or keyword_set(help) then begin
                 get_help,'transns' & return & endif
;
ans=' '
print,'Have you attached NSAVE origin file to OFFLINE data,'
print,'switched to OFFLINE, and attached the NSAVE '
print,'destination file as NSAVE? (y or n)'
;
ans=get_kbrd(1)
if(ans ne 'y') then return
;
print,'Do you want to transfer starting at ',ns1,' and ending at ',ns2
print,'with the first NSAVE slot in the destination file = ',nscopyno,' ?'
print,'(y or n or q to quit)'
print
;
ans=get_kbrd(1)
;
if ans eq 'q' then return
;
if(ans eq 'n') then begin
               print,'Enter new NS range and destination file starting slot number'
               read,ns1,ns2,nscopyno
              end
;
for i=ns1,ns2 do begin
              get,i
              putavns,nscopyno
              nscopyno=nscopyno+1
          end
      end
;
return
end
