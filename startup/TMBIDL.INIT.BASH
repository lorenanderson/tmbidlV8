#
#  TMBIDL V8.1 INITIALIZATION FILE
# new installations should change lines 12 and 15
# tmb Aug 2018 for new NINKASI
#
# this is the default IDL path. 
# ***THIS IS DEPENDENT ON YOUR IDL INSTALLTION AND SHOULD BE CHANGED***
# start normal idl, and get the path from there
# idl
# print,!path
# then copy that path here 
export DEFAULT_IDL_PATH=/usr/local/exelis/idl82/lib/bridges:/usr/local/exelis/idl82/lib/dicomex:/usr/local/exelis/idl82/lib/datatypes:/usr/local/exelis/idl82/lib/utilities:/usr/local/exelis/idl82/lib/imsl:/usr/local/exelis/idl82/lib/hook:/usr/local/exelis/idl82/lib/itools/ui_widgets:/usr/local/exelis/idl82/lib/itools/components:/usr/local/exelis/idl82/lib/itools/framework:/usr/local/exelis/idl82/lib/itools:/usr/local/exelis/idl82/lib/obsolete:/usr/local/exelis/idl82/lib/wavelet/data:/usr/local/exelis/idl82/lib/wavelet/source:/usr/local/exelis/idl82/lib/graphics:/usr/local/exelis/idl82/lib:/usr/local/exelis/idl82/examples/data:/usr/local/exelis/idl82/examples/ogc/wms:/usr/local/exelis/idl82/examples/ogc/wcs:/usr/local/exelis/idl82/examples/HP_TIFF:/usr/local/exelis/idl82/examples/demo/demoslideshows/slideshowsrc:/usr/local/exelis/idl82/examples/demo/demosrc:/usr/local/exelis/idl82/examples/demo/demodata:/usr/local/exelis/idl82/examples/demo:/usr/local/exelis/idl82/examples/widgets/wexmast:/usr/local/exelis/idl82/examples/widgets:/usr/local/exelis/idl82/examples/imsl:/usr/local/exelis/idl82/examples/doc/sdf:/usr/local/exelis/idl82/examples/doc/language:/usr/local/exelis/idl82/examples/doc/signal:/usr/local/exelis/idl82/examples/doc/image:/usr/local/exelis/idl82/examples/doc/bridges:/usr/local/exelis/idl82/examples/doc/plot:/usr/local/exelis/idl82/examples/doc/dicom:/usr/local/exelis/idl82/examples/doc/file_io:/usr/local/exelis/idl82/examples/doc/widgets:/usr/local/exelis/idl82/examples/doc/utilities:/usr/local/exelis/idl82/examples/doc/objects:/usr/local/exelis/idl82/examples/doc/itools:/usr/local/exelis/idl82/examples/doc/shaders:/usr/local/exelis/idl82/examples/mjpeg2000:/usr/local/exelis/idl82/examples/misc:/usr/local/exelis/idl82/examples:/usr/local/exelis/idl82/idlde/plugins/com.rsi.idldt_8.2.3/icons

# this is the location of your tmbidl installation and SHOULD BE CHANGED
export LOCAL_TMBIDL=/mnt/drang/idl/tmbidlV8/

# This is where we are going to set the new path
export IDL_PATH=~

export VERSION=v8.1

export IDL_STARTUP=${LOCAL_TMBIDL}startup/STARTUP.TMBIDL

export IDL_PATH=${IDL_PATH}:${LOCAL_IDL}data/

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/pro/

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/pro/flags

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/colors

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/lines

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/astrolib

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/astrolib/pro

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/astrolib/DOC

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/astrolib/DOC/html

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/textoidl

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/coyote     

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/markwardt

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/saves

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/archive

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/utilities

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/RRL

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/RRL/pro

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/KANG

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/KANG/pro

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/HI_Models

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/HI_Models/pro

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}sandboxes/tmb/

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}sandboxes/lda/

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}sandboxes/dsb/

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}sandboxes/rtr/

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}sandboxes/dan/

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}sandboxes/jd/

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/unipops

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/GRS

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/GRS/pro

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/buao

export IDL_PATH=${IDL_PATH}:${LOCAL_TMBIDL}source/arecibo

# Now, stick on the default IDL path
export IDL_PATH=${IDL_PATH}:${DEFAULT_IDL_PATH}
# Interesting choice here BASH works differently in that
# this line of code makes IDL search its default path LAST
# notice too that there is no default printer set so this
# file is incomplete
