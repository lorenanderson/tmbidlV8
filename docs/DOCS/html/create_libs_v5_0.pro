;+
;NAME:
;  CREATE_DOC
;
;   create_doc.pro   Create html documentation file for a specified directory
;   --------------   using a modified version of mk_html_help.pro.
;
;                    Usage: create_doc, '/users/tbania/idl/v3.0/', '/users/dbalser/testfile3.html', 
;                    'GBT_IDL DATA REDUCTION PACKAGE V3.0'
;
;                    Hardwired at present for BU installation
;-
pro create_libs_v5_0, dir, outfile, title
;
dir=strarr(2)
dir=['/idl/idl/astrolib/pro/','/idl/idl/textoidl/']
outfile='/idl/idl/v5.0/DOCS/TMBIDL_LIBS_V5_0.html'
title='EXTERNAL FILES USED BY TMBIDL V5.0'
;
filenames=file_search(dir+'*.pro')
mk_html_libs, filenames, outfile, dir, dirout, title=title, strict=1, verbose=1
;
return
end
