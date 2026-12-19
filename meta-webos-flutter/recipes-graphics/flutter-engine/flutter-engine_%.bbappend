# webOS images run apps in release mode only. Building the debug and profile
# engines as well would triple the engine compile.
PACKAGECONFIG:remove = "debug profile"
