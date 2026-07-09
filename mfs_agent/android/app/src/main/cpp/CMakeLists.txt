# Native utility library for the customer app (libtapcodec.so).
#
# Deliberately minimal and self-contained: a vendored public-domain SHA-256 plus one
# JNI entry point. No OpenSSL/BoringSSL — their symbols are obvious dynamic-
# instrumentation targets and add size for no benefit here.
#
# Hardening:
#  * -fvisibility=hidden        → only the JNIEXPORT'ed entry point is in the dynamic
#                                 symbol table; internal helpers are not.
#  * --gc-sections + function/  → dead code removed, smaller attack surface to read.
#    data sections
#  * --strip-all                → no symtab/debug info in the shipped .so (AGP also
#                                 strips release libs; this makes it unconditional).
#  * max-page-size=16384        → 16 KB page alignment (Play requirement at targetSdk 35+).
cmake_minimum_required(VERSION 3.22.1)

project(tapcodec C)

add_library(tapcodec SHARED
        sha256.c
        tapcodec.c)

target_compile_options(tapcodec PRIVATE
        -Os
        -fvisibility=hidden
        -ffunction-sections
        -fdata-sections)

target_link_options(tapcodec PRIVATE
        "-Wl,--gc-sections"
        "-Wl,--strip-all"
        "-Wl,-z,max-page-size=16384")
