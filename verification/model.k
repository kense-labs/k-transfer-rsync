import std;
import transfer_rsync from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let bases = ["", "AABBCC", "ABCDEF"];
    let tgts = ["", "AABBCC", "XAAYCC", "ZZZZ"];
    let cszs = [1, 2, 4, 65];
    for bi in 3 {
        for ti in 4 {
            for ci in 4 {
                let r = transfer_rsync::compute_delta(bases[bi], tgts[ti], cszs[ci]);
                let exp = cszs[ci] >= 2 && cszs[ci] <= 64;
                let post = if exp {
                    r.rc == 0 && (r.matched_bytes + r.literal_bytes == tgts[ti].len) && (r.matched_bytes == r.matched_chunks * cszs[ci])
                } else {
                    r.rc == 1 && r.matched_bytes == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
