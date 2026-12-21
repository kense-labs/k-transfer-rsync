namespace transfer_rsync_core;
import std;

// Adler-32-style rolling block checksum
inline fn weak_sum(data: const u8[:], start: i64, length: i64) -> u64 {
    var a: u64 = 1;
    var b: u64 = 0;
    let sub = data[start..start + length];
    for i in length {
        a += sub[i] as u64;
        b += a;
    }
    a %= 65521;
    b %= 65521;
    return (b << 16) | a;
}

inline fn strong_sum(data: const u8[:], start: i64, length: i64) -> u64 {
    var h: u64 = 1469598103934665603;
    let sub = data[start..start + length];
    for i in length { h = (h ^ (sub[i] as u64)) * 1099511628211; }
    return h;
}
