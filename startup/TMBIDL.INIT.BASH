#
#  TMBIDL V7.1 INITIALIZATION FILE  Boston University 5 August 2013 
#
#  On NINKASI IDL lives in the directory: /usr/local/itt/idl81
#  We are thus runnind IDL v8.1
#
#  IDL has changed its directory structure so we need to expand the path
#
#  Put everything you can think of in this path.  In particular, you 
#  need to provide paths to packages that might not be loaded
#
#
#  MODIFIED VERSION FOR BASH at UVA
#  TVW 6 June 2013
#  TMB 5 August 2013  obviously could not test it at BU ... 
#

export LOCAL_IDL=~/tmbidl/

export VERSION=v7.1/

export LOCAL_TMBIDL=${LOCAL_IDL}${VERSION}

export IDL_STARTUP=${LOCAL_TMBIDL}startup/STARTUP.TMBIDL

export IDL_PATH=~:/common/ittvis/idl70/lib/bridges:/common/ittvis/idl70/lib/dicomex:/common/ittvis/idl70/lib/hook:/common/ittvis/idl70/lib/imsl:/common/ittvis/idl70/lib/itools/components:/common/ittvis/idl70/lib/itools/framework:/common/ittvis/idl70/lib/itools/ui_widgets:/common/ittvis/idl70/lib/itools:/common/ittvis/idl70/lib/obsolete:/common/ittvis/idl70/lib/utilities:/common/ittvis/idl70/lib/wavelet/data:/common/ittvis/idl70/lib/wavelet/source:/common/ittvis/idl70/lib:/common/ittvis/idl70/examples/HP_TIFF:/common/ittvis/idl70/examples/data:/common/ittvis/idl70/examples/demo/demodata:/common/ittvis/idl70/examples/demo/demoslideshows/slideshowsrc:/common/ittvis/idl70/examples/demo/demosrc:/common/ittvis/idl70/examples/demo:/common/ittvis/idl70/examples/doc/bridges:/common/ittvis/idl70/examples/doc/dicom:/common/ittvis/idl70/examples/doc/file_io:/common/ittvis/idl70/examples/doc/image:/common/ittvis/idl70/examples/doc/itools:/common/ittvis/idl70/examples/doc/language:/common/ittvis/idl70/examples/doc/objects:/common/ittvis/idl70/examples/doc/plot:/common/ittvis/idl70/examples/doc/sdf:/common/ittvis/idl70/examples/doc/shaders:/common/ittvis/idl70/examples/doc/signal:/common/ittvis/idl70/examples/doc/utilities:/common/ittvis/idl70/examples/doc/widgets:/common/ittvis/idl70/examples/imsl:/common/ittvis/idl70/examples/misc:/common/ittvis/idl70/examples/mjpeg2000:/common/ittvis/idl70/examples/ogc/wcs:/common/ittvis/idl70/examples/ogc/wms:/common/ittvis/idl70/examples/widgets/wexmast:/common/ittvis/idl70/examples/widgets:/common/ittvis/idl70/examples

export IDL_PATH=${IDL_PATH}:${LOCAL_IDL}data

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}pro/

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}pro/flags

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}colors

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}lines

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}astrolib

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}astrolib/pro

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}astrolib/DOC

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}astrolib/DOC/html

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}textoidl

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}coyote

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}markwardt

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}saves

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}archive

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}utilities

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}RRL

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}RRL/pro

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}KANG

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}KANG/pro

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}HI_Models

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}HI_Models/pro

export IDL_PATH=${IDL_PATH}:${LOCAL_IDL}sandboxes/tmb/

export IDL_PATH=${IDL_PATH}:${LOCAL_IDL}sandboxes/lda/

export IDL_PATH=${IDL_PATH}:${LOCAL_IDL}sandboxes/dsb/

export IDL_PATH=${IDL_PATH}:${LOCAL_IDL}sandboxes/rtr/

export IDL_PATH=${IDL_PATH}:${LOCAL_IDL}sandboxes/tvw/

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}unipops

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}GRS

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}GRS/pro

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}buao

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}arecibo
