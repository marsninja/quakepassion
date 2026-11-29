# phase2_pak_tests

Phase 2 tests: the PAK archive reader, exercised on synthetic archives
built in memory — no id assets required, embedded NULs included on purpose.

## build_pak

Build a well-formed pak from parallel name/payload lists: payloads first
(directly after the header, like real paks), directory last. Parallel lists
rather than (name, payload) tuples: tuple destructuring and per-index tuple
element types are still unsupported on the na pathway (upstream issue).
