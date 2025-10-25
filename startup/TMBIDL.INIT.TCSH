#
#  TMBIDL V8.1 INITIALIZATION FILE
#  Aug 2018 for new NINKASI by tmb
#  new installations should change lines 11 and 14

# this is the default IDL path. 
# ***THIS IS DEPENDENT ON YOUR IDL INSTALLTION AND SHOULD BE CHANGED***
# start normal idl, and get the path from there
# idl
# print,!path
# then copy that path here 
setenv DEFAULT_IDL_PATH /usr/local/exelis/idl82/lib/bridges:/usr/local/exelis/idl82/lib/dicomex:/usr/local/exelis/idl82/lib/datatypes:/usr/local/exelis/idl82/lib/utilities:/usr/local/exelis/idl82/lib/imsl:/usr/local/exelis/idl82/lib/hook:/usr/local/exelis/idl82/lib/itools/ui_widgets:/usr/local/exelis/idl82/lib/itools/components:/usr/local/exelis/idl82/lib/itools/framework:/usr/local/exelis/idl82/lib/itools:/usr/local/exelis/idl82/lib/obsolete:/usr/local/exelis/idl82/lib/wavelet/data:/usr/local/exelis/idl82/lib/wavelet/source:/usr/local/exelis/idl82/lib/graphics:/usr/local/exelis/idl82/lib:/usr/local/exelis/idl82/examples/data:/usr/local/exelis/idl82/examples/ogc/wms:/usr/local/exelis/idl82/examples/ogc/wcs:/usr/local/exelis/idl82/examples/HP_TIFF:/usr/local/exelis/idl82/examples/demo/demoslideshows/slideshowsrc:/usr/local/exelis/idl82/examples/demo/demosrc:/usr/local/exelis/idl82/examples/demo/demodata:/usr/local/exelis/idl82/examples/demo:/usr/local/exelis/idl82/examples/widgets/wexmast:/usr/local/exelis/idl82/examples/widgets:/usr/local/exelis/idl82/examples/imsl:/usr/local/exelis/idl82/examples/doc/sdf:/usr/local/exelis/idl82/examples/doc/language:/usr/local/exelis/idl82/examples/doc/signal:/usr/local/exelis/idl82/examples/doc/image:/usr/local/exelis/idl82/examples/doc/bridges:/usr/local/exelis/idl82/examples/doc/plot:/usr/local/exelis/idl82/examples/doc/dicom:/usr/local/exelis/idl82/examples/doc/file_io:/usr/local/exelis/idl82/examples/doc/widgets:/usr/local/exelis/idl82/examples/doc/utilities:/usr/local/exelis/idl82/examples/doc/objects:/usr/local/exelis/idl82/examples/doc/itools:/usr/local/exelis/idl82/examples/doc/shaders:/usr/local/exelis/idl82/examples/mjpeg2000:/usr/local/exelis/idl82/examples/misc:/usr/local/exelis/idl82/examples:/usr/local/exelis/idl82/idlde/plugins/com.rsi.idldt_8.2.3/icons

# this is the location of tmbidl on your system AND SHOULD BE CHANGED
setenv LOCAL_TMBIDL /mnt/drang/idl/tmbidlV8/

# This is where we are going to set the new path
setenv IDL_PATH ~

setenv VERSION v8.1

setenv IDL_STARTUP ${LOCAL_TMBIDL}startup/STARTUP.TMBIDL

setenv IDL_PATH ${IDL_PATH}:${LOCAL_IDL}data/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/pro/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/pro/flags

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/colors

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/lines

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/astrolib

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/astrolib/pro

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/astrolib/DOC

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/astrolib/DOC/html

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/textoidl

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/coyote     

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/markwardt

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/saves

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/archive

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/utilities

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/RRL

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/RRL/pro

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/KANG

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/KANG/pro

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/HI_Models

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/HI_Models/pro

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}sandboxes/tmb/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}sandboxes/lda/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}sandboxes/dsb/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}sandboxes/rtr/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}sandboxes/tvw/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}sandboxes/jd/

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/unipops

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/GRS

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/GRS/pro

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/buao

setenv IDL_PATH ${IDL_PATH}:${LOCAL_TMBIDL}source/arecibo

# Now, stick on the default IDL path
setenv IDL_PATH ${IDL_PATH}:${DEFAULT_IDL_PATH}

#
setenv PSPRINTER 'lp0'         # printer in room CAS 510 at BU
#setenv PSPRINTER 'lp'         # printer	in Reber 105
#setenv PSPRINTER 'ops4050'    # printer in GBT control room
