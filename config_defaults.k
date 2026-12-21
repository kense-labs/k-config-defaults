namespace config_defaults;
import std;
struct Entry { key: u8[..127] = "", value: u8[..1023] = "", layer: i64 = 0, line: i64 = 0 }
struct Problem { key: u8[..127] = "", line: i64 = 0, layer: i64 = 0 }
inline fn problem(err: Problem&, key: const u8[:], line: i64, layer: i64, code: i64) -> i64 {
    err.key = key[0..(if key.len > 127 { 127 } else { key.len })]; err.line = line; err.layer = layer; return code;
}
inline fn valid_key(key: const u8[:]) -> bool {
    if key.len == 0 || key.len > 127 { return false; }
    var first = true; for c in key {
        if c == 46 { if first { return false; } first = true; continue; }
        if c != 95 && !ascii::is_alpha(c) && (first || (c != 45 && !ascii::is_digit(c))) { return false; } first = false;
    }
    return !first;
}
inline fn lookup(rows: const Entry[:], key: const u8[:]) -> i64 {
    for i in rows.len { if rows[i].key[..] == key { return i; } } return -1;
}
fn check_rows(rows: const Entry[:], err: Problem&) -> i64 {
    for i in rows.len { let r = rows[i];
        if r.layer < 0 || r.line < 0 || !valid_key(r.key[..]) || contains(r.value[..], 0) { return problem(err, r.key[..], r.line, r.layer, 1); }
        if lookup(rows[0..i], r.key[..]) >= 0 { return problem(err, r.key[..], r.line, r.layer, 2); }
    } return 0;
}
inline fn defaults_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid field"; } if rc == 2 { return "duplicate key"; } return "invalid source layer"; }
// Layer zero supplies defaults. An explicit empty string is a present value.
fn apply_defaults(rows: Entry[>..]&, defaults: const Entry[:], err: Problem&, added: i64&) -> i64 {
    let a = check_rows(rows, err); if a != 0 { return a; } let b = check_rows(defaults, err); if b != 0 { return b; }
    for item in defaults {
        if item.layer != 0 { return problem(err, item.key[..], item.line, item.layer, 3); }
        let i = lookup(rows, item.key[..]);
        if i >= 0 && rows[i].layer == 0 && rows[i].value[..] != item.value[..] { return problem(err, item.key[..], item.line, 0, 2); }
    }
    let before = rows.len; for item in defaults { if lookup(rows, item.key[..]) < 0 { rows.push(item); } }
    added = rows.len - before; return 0;
}
