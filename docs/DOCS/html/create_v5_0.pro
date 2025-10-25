;+
;NAME:
;  create_v5_0
;
;   create_v5_0  Create html documentation file for a specified directory
;   -----------  using a modified version of mk_html_help.pro.
;
;        Usage: create_v5_0, '/users/tbania/idl/v3.0/', '/users/dbalser/testfile3.html', 
;                    'GBT_IDL DATA REDUCTION PACKAGE V3.0'
;
;                    Hardwired at present for BU installation
;-
pro create_v5_0, dir, outfile, title
;
; Add as many directories as you wish to see:
;
dir=strarr(6)
dir=['/idl/idl/v5.0/',   '/idl/idl/continuum','/idl/idl/archive/', $
     '/idl/idl/lines/',  '/idl/idl/unipops/', '/idl/idl/GRS/']
;
; Change this outfile to match local needs.
;
outfile='/idl/idl/v5.0/DOCS/TMBIDL_V5_0.html'
title='TMBIDL SINGLE DISH DATA REDUCTION SYSTEM'
;
filenames=file_search(dir+'*.pro')
mk_html_v5_0, filenames, outfile, dir, dirout, title=title, strict=1, verbose=1
;
return
end
