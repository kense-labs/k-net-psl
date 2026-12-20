import std;
import net_psl from "..";

fn main() {
    let rules = "com\nco.uk\n*.ck\n!www.ck\ngithub.io";
    var suf: u8[>..] = [];
    var reg: u8[>..] = [];

    // 01: normal, multi-label, wildcard, and exception rules
    let r1 = net_psl::domain_suffix(rules, "api.example.co.uk", suf, reg);
    assert(r1.ok && suf[..] == "co.uk" && reg[..] == "example.co.uk");
    let r2 = net_psl::domain_suffix(rules, "a.b.ck", suf, reg);
    assert(r2.ok && suf[..] == "b.ck" && reg[..] == "a.b.ck");
    let r3 = net_psl::domain_suffix(rules, "www.ck", suf, reg);
    assert(r3.ok && r3.exception_hit && suf[..] == "ck" && reg[..] == "www.ck");

    // 02: bare public suffix & invalid domain diagnostics
    var ks = str("keep");
    var kr = str("keep");
    let e1 = net_psl::domain_suffix(rules, "co.uk", ks, kr);
    assert(!e1.ok && e1.rc == 2 && net_psl::psl_diagnostic(e1.rc) == "bare_public_suffix_not_registrable" && ks[..] == "keep");
    let e2 = net_psl::domain_suffix(rules, "bad..host", ks, kr);
    assert(!e2.ok && e2.rc == 1 && net_psl::psl_diagnostic(e2.rc) == "invalid_host_domain");

    // 03: isolated replay
    let r4 = net_psl::domain_suffix(rules, "app.kense.github.io", suf, reg);
    assert(r4.ok && suf[..] == "github.io" && reg[..] == "kense.github.io");
    // diagnostic coverage
    assert(net_psl::psl_diagnostic(0) == "ok");
    assert(net_psl::psl_diagnostic(1) == "invalid_host_domain");
    assert(net_psl::psl_diagnostic(2) == "bare_public_suffix_not_registrable");
    assert(net_psl::psl_diagnostic(99) == "unknown_psl_error");
    assert(net_psl::psl_diagnostic(-1) == "unknown_psl_error");
    print("E2E OK");
}
