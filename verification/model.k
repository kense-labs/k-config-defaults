import std;
import config_defaults from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let keys = ["x", "y", "z"]; var k = 0;
    for present in 8 { for supplied in 8 { for fault in 3 {
        var rows: config_defaults::Entry[>..] = []; var defs: config_defaults::Entry[>..] = []; var want_added = 0;
        for i in 3 {
            if ((present >> i) & 1) == 1 { rows.push(config_defaults::Entry { key: keys[i], layer: 2, line: i + 1, .. }); }
            if ((supplied >> i) & 1) == 1 { defs.push(config_defaults::Entry { key: keys[i], value: "D", line: i + 4, .. }); if ((present >> i) & 1) == 0 { want_added += 1; } }
        }
        if fault == 1 { defs.push(config_defaults::Entry { key: "z.", line: 8, .. }); }
        if fault == 2 { defs.push(config_defaults::Entry { key: "other", layer: 1, line: 9, .. }); }
        var e = config_defaults::Problem { .. }; var n = 99; let prior = rows.len;
        let rc = config_defaults::apply_defaults(rows, defs, e, n); let want = fault == 0;
        var ok = if want { n == want_added && rows.len == prior + n } else { n == 99 && rows.len == prior && e.line == fault + 7 };
        for i in 3 { let id = config_defaults::lookup(rows, keys[i]); if ((present >> i) & 1) == 1 {
            if id < 0 || rows[id].layer != 2 || rows[id].value.len != 0 { ok = false; }
        } else if want && ((supplied >> i) & 1) == 1 {
            if id < 0 || rows[id].layer != 0 || rows[id].value[..] != "D" || rows[id].line != i + 4 { ok = false; }
        } else if id >= 0 { ok = false; } }
        law(k, want, rc == 0, ok); k += 1;
    } } }
}
