namespace transfer_rsync_core;
import std;

// Adler-32-style rolling block checksum
fn weak_sum(data: const u8[:], start: i64, length: i64) -> u64 {
    var a: u64 = 1;
    var b: u64 = 0;
    for i in length {
        a = (a + (data[start + i] as u64)) % 65521;
        b = (b + a) % 65521;
    }
    return (b << 16) | a;
}

fn strong_sum(data: const u8[:], start: i64, length: i64) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in length { h = (h ^ (data[start + i] as u64)) * 1099511628211; }
    return h;
}
