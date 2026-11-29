import os;
import time;

with entry {
    specs = (os.getenv("QP_MAPS") or "").split();
    if not specs {
        specs = originals_of((os.getenv("QP_PROOF_GAMES") or "q1").split());
    }
    keep = os.getenv("QP_PROOF_CORPUS", "") != "";
    clean = 0;
    for spec in specs {
        began = time.time();
        try {
            atlas = read_essence(spec);
        } except Exception as failure {
            print("PROOF", spec, "could not be read:", str(failure));
            continue;
        }
        ok = essence_clean(atlas);
        if ok {
            clean += 1;
        }
        print(
            "PROOF",
            spec,
            "clean" if ok else "NOT",
            "in",
            round(time.time() - began, 1),
            "s |",
            " | ".join(atlas.notes),
        );
        if not ok and os.getenv("QP_PROOF_WHY", "1") != "0" {
            for line in explain_proof(atlas, prove_level(atlas)) {
                print("PROOF", spec, "  ", line);
            }
        }
        if keep {
            save_essence(atlas, spec);
        }
    }
    print("PROOF clean", clean, "of", len(specs));
}
