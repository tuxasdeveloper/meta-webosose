# Flutter runtime and the sample app; WEBOS_FLUTTER_IN_IMAGE = "0" leaves them
# out.
IMAGE_INSTALL:append = "${@' packagegroup-webos-flutter' if d.getVar('WEBOS_FLUTTER_IN_IMAGE') == '1' else ''}"
