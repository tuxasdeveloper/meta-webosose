FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

# ntpd segfaults at boot if an address cannot be bound yet, e.g. a tentative
# IPv6 link-local address, and the service is not restarted.
SRC_URI += "file://0001-ntp_io-fix-NULL-dereference-when-bind-fails.patch"
