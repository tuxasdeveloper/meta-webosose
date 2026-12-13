# webOS generates only en_US.UTF-8, so the German locale some tests ask for is
# not available as a package
RDEPENDS:${PN}-ptest:remove = "locale-base-de-de"
