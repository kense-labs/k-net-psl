namespace net_psl_core;
import std;

fn lower_eq(a: const u8[:], b: const u8[:]) -> bool {
    if a.len != b.len { return false; }
    for i in a.len {
        var x = a[i];
        var y = b[i];
        if x >= 65 && x <= 90 { x += 32; }
        if y >= 65 && y <= 90 { y += 32; }
        if x != y { return false; }
    }
    return true;
}

fn split_labels(s: const u8[:], starts: i64[16]&, ends: i64[16]&, count: i64&) -> bool {
    if s.len == 0 { return false; }
    count = 0;
    var st: i64 = 0;
    for i in 0..s.len + 1 {
        if i == s.len || s[i] == 46 {
            if i == st || count >= 16 { return false; }
            starts[count] = st;
            ends[count] = i;
            count += 1;
            st = i + 1;
        }
    }
    return count > 0;
}

// Match rule labels against host labels from right to left.
// Returns matched suffix label count, or 0 if no match.
fn match_rule(
    host:     const u8[:],
    hs:       i64[16],
    he:       i64[16],
    hn:       i64,
    rule_raw: const u8[:],
    is_exc:   bool&,
) -> i64 {
    is_exc = false;
    var r = rule_raw;
    if r.len == 0 { return 0; }
    if r[0] == 33 { // '!'
        is_exc = true;
        r = r[1..];
    }
    var rs: i64[16] = [0; 16];
    var re: i64[16] = [0; 16];
    var rn: i64     = 0;
    if !split_labels(r, rs, re, rn) { return 0; }
    if rn > hn { return 0; }
    for i in rn {
        let rl = r[rs[rn - 1 - i]..re[rn - 1 - i]];
        let hl = host[hs[hn - 1 - i]..he[hn - 1 - i]];
        if rl.len == 1 && rl[0] == 42 {
            // '*' wildcard matches any single label
        } else if !lower_eq(rl, hl) {
            return 0;
        }
    }
    if is_exc { return rn - 1; }
    return rn;
}
