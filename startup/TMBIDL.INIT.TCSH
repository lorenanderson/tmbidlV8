#
#  TMBIDL V7.1 INITIALIZATION FILE  Boston University 5 August 2013
#
#  On NINKASI IDL lives in the directory: /usr/local/itt/idl81
#  We are thus running IDL v8.1
#
#  IDL has changed its directory structure so we need to expand the path
#
#  Put everything you can think of in this path.  In particular, you 
#  need to provide paths to packages that might not be loaded
#

#setenv IDL_PATH ~:/usr/local/itt/idl/idl81/lib:/usr/local/itt/idl/idl81/examples:/usr/local/itt/idl/idl81/examples/doc

setenv IDL_PATH ~:/usr/local/itt/idl/idl81/lib/hook:/usr/local/itt/idl/idl81/lib/bridges:/usr/local/itt/idl/idl81/lib/wavelet/source:/usr/local/itt/idl/idl81/lib/wavelet/data:/usr/local/itt/idl/idl81/lib/datatypes:/usr/local/itt/idl/idl81/lib/graphics:/usr/local/itt/idl/idl81/lib/dicomex:/usr/local/itt/idl/idl81/lib/imsl:/usr/local/itt/idl/idl81/lib/utilities:/usr/local/itt/idl/idl81/lib/itools/ui_widgets:/usr/local/itt/idl/idl81/lib/itools/components:/usr/local/itt/idl/idl81/lib/itools/framework:/usr/local/itt/idl/idl81/lib/itools:/usr/local/itt/idl/idl81/lib/obsolete:/usr/local/itt/idl/idl81/lib:/usr/local/itt/idl/idl81/examples/mjpeg2000:/usr/local/itt/idl/idl81/examples/doc/dicom:/usr/local/itt/idl/idl81/examples/doc/bridges:/usr/local/itt/idl/idl81/examples/doc/objects:/usr/local/itt/idl/idl81/examples/doc/image:/usr/local/itt/idl/idl81/examples/doc/plot:/usr/local/itt/idl/idl81/examples/doc/sdf:/usr/local/itt/idl/idl81/examples/doc/utilities:/usr/local/itt/idl/idl81/examples/doc/itools:/usr/local/itt/idl/idl81/examples/doc/shaders:/usr/local/itt/idl/idl81/examples/doc/language:/usr/local/itt/idl/idl81/examples/doc/signal:/usr/local/itt/idl/idl81/examples/doc/widgets:/usr/local/itt/idl/idl81/examples/doc/file_io:/usr/local/itt/idl/idl81/examples/ogc/wcs:/usr/local/itt/idl/idl81/examples/ogc/wms:/usr/local/itt/idl/idl81/examples/HP_TIFF:/usr/local/itt/idl/idl81/examples/data:/usr/local/itt/idl/idl81/examples/imsl:/usr/local/itt/idl/idl81/examples/demo/demodata:/usr/local/itt/idl/idl81/examples/demo/demosrc:/usr/local/itt/idl/idl81/examples/demo/demoslideshows/slideshowsrc:/usr/local/itt/idl/idl81/examples/demo:/usr/local/itt/idl/idl81/examples/widgets/wexmast:/usr/local/itt/idl/idl81/examples/widgets:/usr/local/itt/idl/idl81/examples/misc:/usr/local/itt/idl/idl81/examples


setenv LOCAL_IDL /idl/tmbidl/

setenv VERSION v7.1/

setenv LOCAL_TMBIDL ${LOCAL_IDL}${VERSION}

setenv IDL_STARTUP ${LOCAL_TMBIDL}startup/STARTUP.TMBIDL

setenv IDL_PATH ${IDL_PATH}:${LOCAL_IDL}data

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}pro/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}pro/flags

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}colors

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}lines

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}astrolib

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}astrolib/pro

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}astrolib/DOC

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}astrolib/DOC/html

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}textoidl

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}coyote     

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}markwardt

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}saves

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}archive

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}utilities

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}RRL

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}RRL/pro

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}KANG

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}KANG/pro

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}HI_Models

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}HI_Models/pro

setenv IDL_PATH ${IDL_PATH}:${LOCAL_IDL}sandboxes/tmb/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_IDL}sandboxes/lda/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_IDL}sandboxes/dsb/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_IDL}sandboxes/rtr/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_IDL}sandboxes/tvw/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}unipops

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}GRS

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}GRS/pro

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}buao

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}arecibo

#
setenv PSPRINTER 'lp0'         # printer in main office at BU
#setenv PSPRINTER 'lp'         # printer	in Reber 105
#setenv PSPRINTER 'ops4050'    # printer in GBT control room
