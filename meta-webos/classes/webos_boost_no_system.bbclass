# Boost 1.90 no longer provides boost_system (it is header-only), so drop it from
# the components that find_package(Boost) asks for.
do_configure:prepend() {
    find ${S} -name CMakeLists.txt -exec sed -i -E '/find_package *\( *Boost/ s/[[:space:]]+system([[:space:]]|\))/\1/' {} +
}
