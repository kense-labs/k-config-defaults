namespace config_defaults;
import std;

struct Entry { key: u8[..127] = "", value: u8[..1023] = "", layer: i64 = 0, line: i64 = 0 }
struct Problem { key: u8[..127] = "", line: i64 = 0, layer: i64 = 0 }

inline fn problem(err: Problem&, key: const u8[:], line: i64, layer: i64, code: i64) -> i64 {
    err.key = key[0..(if key.len > 127 { 127 } else { key.len })];
    err.line = line;
    err.layer = layer;
    return code;
}

inline fn valid_key(key: const u8[:]) -> bool {
    if key.len == 0 || key.len > 127 { return false; }
    var first = true;
    for c in key {
        if c == 46 { if first { return false; } first = true; continue; }
        if c != 95 && !ascii::is_alpha(c) && (first || (c != 45 && !ascii::is_digit(c))) { return false; }
        first = false;
    }
    return !first;
}

inline fn lookup(rows: const Entry[:], key: const u8[:]) -> i64 {
    for i in rows.len {
        if rows[i].key[..] == key { return i; }
    }
    return -1;
}

inline fn has(rows: const Entry[:], key: const u8[:]) -> bool {
    return lookup(rows, key) >= 0;
}

inline fn get(rows: const Entry[:], key: const u8[:]) -> const u8[:] {
    let i = lookup(rows, key);
    return if i < 0 { "" } else { rows[i].value[..] };
}

inline fn get_or(rows: const Entry[:], key: const u8[:], fallback: const u8[:]) -> const u8[:] {
    let i = lookup(rows, key);
    return if i < 0 { fallback } else { rows[i].value[..] };
}

inline fn is_default(rows: const Entry[:], key: const u8[:]) -> bool {
    let i = lookup(rows, key);
    return i >= 0 && rows[i].layer == 0;
}

inline fn count_defaults(rows: const Entry[:]) -> i64 {
    var n = 0;
    for i in rows.len {
        if rows[i].layer == 0 { n += 1; }
    }
    return n;
}

inline fn check_rows(rows: const Entry[:], err: Problem&) -> i64 {
    for i in rows.len {
        if rows[i].layer < 0 || rows[i].line < 0 || !valid_key(rows[i].key[..]) || contains(rows[i].value[..], 0) {
            return problem(err, rows[i].key[..], rows[i].line, rows[i].layer, 1);
        }
        if lookup(rows[0..i], rows[i].key[..]) >= 0 {
            return problem(err, rows[i].key[..], rows[i].line, rows[i].layer, 2);
        }
    }
    return 0;
}

inline fn defaults_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid field"; }
    if rc == 2 { return "duplicate key"; }
    return "invalid source layer";
}

// Layer zero supplies defaults. An explicit empty string is a present value.
fn apply_defaults(rows: Entry[>..]&, defaults: const Entry[:], err: Problem&, added: i64&) -> i64 {
    let a = check_rows(rows, err);
    if a != 0 { return a; }
    let b = check_rows(defaults, err);
    if b != 0 { return b; }
    for j in defaults.len {
        if defaults[j].layer != 0 {
            return problem(err, defaults[j].key[..], defaults[j].line, defaults[j].layer, 3);
        }
        let i = lookup(rows, defaults[j].key[..]);
        if i >= 0 && rows[i].layer == 0 && rows[i].value[..] != defaults[j].value[..] {
            return problem(err, defaults[j].key[..], defaults[j].line, 0, 2);
        }
    }
    let before = rows.len;
    for j in defaults.len {
        if lookup(rows, defaults[j].key[..]) < 0 {
            rows.push(defaults[j]);
        }
    }
    added = rows.len - before;
    return 0;
}
