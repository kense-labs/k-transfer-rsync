namespace transfer_rsync;
import std;
import .internal.transfer_rsync_core;

struct DeltaSummary {
    ok:             bool = false,
    rc:             i64  = 0,
    matched_chunks: i64  = 0,
    matched_bytes:  i64  = 0,
    literal_bytes:  i64  = 0,
}

inline fn rsync_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_chunk_size"; }
    if rc == 2 { return "basis_exceeds_signature_table"; }
    return "unknown_rsync_error";
}

inline fn compute_delta(basis: const u8[:], target: const u8[:], chunk_sz: i64) -> DeltaSummary {
    if chunk_sz < 2 || chunk_sz > 64 {
        return DeltaSummary { ok: false, rc: 1, .. };
    }
    let n_sig = basis.len / chunk_sz;
    if n_sig > 32 {
        return DeltaSummary { ok: false, rc: 2, .. };
    }
    var weaks:   u64[32] = [0; 32];
    var strongs: u64[32] = [0; 32];
    for i in n_sig {
        weaks[i] = transfer_rsync_core::weak_sum(basis, i * chunk_sz, chunk_sz);
        strongs[i] = transfer_rsync_core::strong_sum(basis, i * chunk_sz, chunk_sz);
    }

    var matched_c: i64 = 0;
    var matched_b: i64 = 0;
    var lit_b:     i64 = 0;
    var pos:       i64 = 0;
    while pos < target.len {
        var hit = false;
        if pos + chunk_sz <= target.len && n_sig > 0 {
            let w = transfer_rsync_core::weak_sum(target, pos, chunk_sz);
            for j in n_sig {
                if weaks[j] == w {
                    if transfer_rsync_core::strong_sum(target, pos, chunk_sz) == strongs[j] {
                        hit = true;
                        break;
                    }
                }
            }
        }
        if hit {
            matched_c += 1;
            matched_b += chunk_sz;
            pos += chunk_sz;
        } else {
            lit_b += 1;
            pos += 1;
        }
    }
    return DeltaSummary {
        ok:             true,
        rc:             0,
        matched_chunks: matched_c,
        matched_bytes:  matched_b,
        literal_bytes:  lit_b,
    };
}
