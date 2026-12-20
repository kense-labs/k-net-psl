import std;
import net_psl from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let rules = "com\nco.uk\n*.ck\n!www.ck\ngithub.io";
    let hosts = [
        "example.com",
        "sub.example.co.uk",
        "x.y.ck",
        "www.ck",
        "user.github.io",
        "com",
        "co.uk",
        "foo.ck",
        "github.io",
        "",
        ".com",
        "a..b.com",
    ];
    let exp_ok = [true, true, true, true, true, false, false, false, false, false, false, false];
    let exp_sl = [1, 2, 2, 1, 2, 1, 2, 2, 2, 0, 0, 0];
    for i in 12 {
        var suf = str("S");
        var reg = str("R");
        let r = net_psl::domain_suffix(rules, hosts[i], suf, reg);
        let exp = exp_ok[i];
        let post = if exp {
            r.rc == 0 && r.registrable && r.suffix_labels == exp_sl[i] && reg.len > suf.len
        } else {
            r.rc != 0 && suf[..] == "S" && reg[..] == "R"
        };
        law(i, exp, r.ok, post);
    }
}
