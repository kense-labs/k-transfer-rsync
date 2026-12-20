import std;
import transfer_rsync from "..";

fn main() {
    // 01: identical & shifted/edited target reuses matching chunks
    let basis = "AAAABBBBCCCC";
    let r1 = transfer_rsync::compute_delta(basis, "AAAABBBBCCCC", 4);
    assert(r1.ok && r1.matched_chunks == 3 && r1.matched_bytes == 12 && r1.literal_bytes == 0);
    let r2 = transfer_rsync::compute_delta(basis, "XXAAAAYYCCCC", 4);
    assert(r2.ok && r2.matched_chunks == 2 && r2.matched_bytes == 8 && r2.literal_bytes == 4);

    // 02: diagnostics for invalid chunk_sz
    let e1 = transfer_rsync::compute_delta(basis, basis, 1);
    assert(!e1.ok && e1.rc == 1 && transfer_rsync::rsync_diagnostic(e1.rc) == "invalid_chunk_size");
    let e2 = transfer_rsync::compute_delta(basis, basis, 65);
    assert(!e2.ok && e2.rc == 1);

    // 03: zero-byte target and chunk_sz=2 boundary
    let r0 = transfer_rsync::compute_delta("abcd", "", 2);
    assert(r0.ok && r0.matched_bytes == 0 && r0.literal_bytes == 0);
    let r3 = transfer_rsync::compute_delta("abcd", "cdab", 2);
    assert(r3.ok && r3.matched_chunks == 2 && r3.literal_bytes == 0);
    // diagnostic coverage
    assert(transfer_rsync::rsync_diagnostic(0) == "ok");
    assert(transfer_rsync::rsync_diagnostic(1) == "invalid_chunk_size");
    assert(transfer_rsync::rsync_diagnostic(2) == "basis_exceeds_signature_table");
    assert(transfer_rsync::rsync_diagnostic(99) == "unknown_rsync_error");
    assert(transfer_rsync::rsync_diagnostic(-1) == "unknown_rsync_error");
    // edge coverage
    let big_basis = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
    let e3 = transfer_rsync::compute_delta(big_basis, "AA", 2);
    assert(!e3.ok && e3.rc == 2 && transfer_rsync::rsync_diagnostic(e3.rc) == "basis_exceeds_signature_table");
    print("E2E OK");
}
