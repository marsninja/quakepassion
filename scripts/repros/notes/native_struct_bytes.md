# native_struct_bytes

C buffer conversion must also run for foreign calls returning a struct.
Build the companion C source as vendor/libqp_ffi_probe.dylib (macOS) or .so.
Both calls must observe first byte 127; the struct must also contain 1 and 2.
