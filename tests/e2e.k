import std;
import config_defaults from "..";
fn main() {
    var rows: config_defaults::Entry[>..] = [];
    var added = 99;
    var e = config_defaults::Problem { .. };
    let defaults = [config_defaults::Entry { key: "db.name", value: "test", line: 1, .. }, config_defaults::Entry { key: "debug", value: "false", line: 2, .. }];
    rows.push(config_defaults::Entry { key: "db.name", value: "", layer: 3, line: 7 });
    assert(config_defaults::apply_defaults(rows, defaults[..], e, added) == 0 && added == 1 && rows[0].value.len == 0 && rows[0].layer == 3 && rows[1].value[..] == "false" && rows[1].line == 2);
    assert(config_defaults::has(rows, "debug") && config_defaults::get(rows, "debug") == "false" && config_defaults::get_or(rows, "missing", "x") == "x");
    assert(config_defaults::is_default(rows, "debug") && !config_defaults::is_default(rows, "db.name") && config_defaults::count_defaults(rows) == 1);
    assert(config_defaults::apply_defaults(rows, defaults[..], e, added) == 0 && added == 0);
    let bad = [config_defaults::Entry { key: "host", .. }, config_defaults::Entry { key: "debug", value: "true", line: 9, .. }];
    assert(config_defaults::defaults_diagnostic(config_defaults::apply_defaults(rows, bad[..], e, added)) == "duplicate key" && e.key[..] == "debug" && e.line == 9 && rows.len == 2 && added == 0);
    var b: config_defaults::Entry[>..] = [];
    assert(config_defaults::apply_defaults(b, defaults[..], e, added) == 0 && added == 2 && b[0].value[..] == "test" && rows[0].value.len == 0);
    print("E2E OK");
}
