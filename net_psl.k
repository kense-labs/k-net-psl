namespace net_psl;
import std;
import .internal.net_psl_core;

struct PslResult {
    ok:            bool = false,
    rc:            i64  = 0,
    suffix_labels: i64  = 0,
    registrable:   bool = false,
    exception_hit: bool = false,
}

inline fn psl_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_host_domain"; }
    if rc == 2 { return "bare_public_suffix_not_registrable"; }
    return "unknown_psl_error";
}

fn domain_suffix(
    rules:      const u8[:],
    host:       const u8[:],
    suffix_out: u8[>..]&,
    reg_out:    u8[>..]&,
) -> PslResult {
    var hs:          i64[16] = [0; 16];
    var he:          i64[16] = [0; 16];
    var host_labels: i64     = 0;
    if !net_psl_core::split_labels(host, hs, he, host_labels) {
        return PslResult { ok: false, rc: 1, .. };
    }
    var best_labels: i64 = 1; // default prevailing '*' rule = TLD
    var best_exc = false;
    var best_rule_len: i64 = 0;

    var start: i64 = 0;
    for i in 0..rules.len + 1 {
        if i == rules.len || rules[i] == 10 {
            if i > start {
                let line = rules[start..i];
                var exc = false;
                let m = net_psl_core::match_rule(host, hs, he, host_labels, line, exc);
                if m > 0 {
                    let eff_len = if exc { m + 1 } else { m };
                    if exc && (!best_exc || eff_len > best_rule_len) {
                        best_exc = true;
                        best_rule_len = eff_len;
                        best_labels = m;
                    } else if !best_exc && eff_len > best_rule_len {
                        best_rule_len = eff_len;
                        best_labels = m;
                    }
                }
            }
            start = i + 1;
        }
    }

    if host_labels <= best_labels {
        return PslResult { ok: false, rc: 2, suffix_labels: best_labels, registrable: false, exception_hit: best_exc };
    }
    let suf_start = hs[(host_labels - best_labels) & 15];
    let reg_idx = if host_labels > best_labels { host_labels - best_labels - 1 } else { 0 };
    let reg_start = hs[(reg_idx) & 15];
    suffix_out.clear();
    for i in suf_start..host.len {
        var c = host[i];
        if c >= 65 && c <= 90 { c += 32; }
        suffix_out.push(c);
    }
    reg_out.clear();
    for i in reg_start..host.len {
        var c = host[i];
        if c >= 65 && c <= 90 { c += 32; }
        reg_out.push(c);
    }
    return PslResult {
        ok:            true,
        rc:            0,
        suffix_labels: best_labels,
        registrable:   true,
        exception_hit: best_exc,
    };
}
