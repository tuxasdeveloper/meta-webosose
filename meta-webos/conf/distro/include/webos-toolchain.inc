# Copyright (c) 2012-2025 LG Electronics, Inc.

IMAGE_LINGUAS = ""

# The C and non-English locales are only runtime dependencies of ptest packages
# (glib-2.0, nlohmann-json); without them their build-deps QA check fails
GLIBC_GENERATE_LOCALES = "en_US.UTF-8 C.UTF-8 de_DE.UTF-8 en_GB.UTF-8 es_ES.UTF-8 fr_FR.UTF-8 ru_RU.UTF-8"
