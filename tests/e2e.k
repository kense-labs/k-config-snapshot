import std;
import config_snapshot from "..";

fn main() {
    var s1 = config_snapshot::Snapshot { .. };
    assert(!config_snapshot::is_frozen(s1));
    assert(config_snapshot::set_entry(s1, "port", "8080") == 0);
    assert(config_snapshot::set_entry(s1, "host", "127.0.0.1") == 0);
    assert(config_snapshot::has_entry(s1, "port") && !config_snapshot::has_entry(s1, "missing"));
    let pv, pok = config_snapshot::get_entry(s1, "port");
    let _, mok = config_snapshot::get_entry(s1, "missing");
    assert(pok && pv == "8080" && !mok);
    assert(config_snapshot::freeze_config(s1) == 0 && config_snapshot::is_frozen(s1) && s1.digest != 0);

    // Different insertion order produces identical canonical digest
    var s2 = config_snapshot::Snapshot { .. };
    assert(config_snapshot::set_entry(s2, "host", "127.0.0.1") == 0);
    assert(config_snapshot::set_entry(s2, "port", "8080") == 0);
    assert(!config_snapshot::snapshots_equal(s1, s2));
    assert(config_snapshot::freeze_config(s2) == 0 && config_snapshot::snapshots_equal(s1, s2));

    // Mutation after freeze rejected
    let rc_m = config_snapshot::set_entry(s1, "host", "0.0.0.0");
    assert(rc_m == 1 && config_snapshot::snapshot_diagnostic(rc_m) == "already_frozen");
    assert(s1.items[0].val[..] == "127.0.0.1");

    // Empty freeze, double freeze, overwrite, prefix-length sorting, capacity & diagnostics
    assert(config_snapshot::freeze_config(s1) == 1);
    var empty = config_snapshot::Snapshot { .. };
    assert(config_snapshot::freeze_config(empty) == 2);
    assert(config_snapshot::set_entry(empty, "", "v") == 3);
    assert(config_snapshot::set_entry(empty, "ab", "1") == 0);
    assert(config_snapshot::set_entry(empty, "ab", "2") == 0);
    assert(config_snapshot::set_entry(empty, "a", "0") == 0);
    assert(config_snapshot::set_entry(empty, "abc", "3") == 0);
    assert(config_snapshot::freeze_config(empty) == 0 && empty.items[0].key[..] == "a");
    var full = config_snapshot::Snapshot { .. };
    var kbuf: u8[>..] = [];
    kbuf.append("k00");
    for i in 16 {
        kbuf[1] = (48 + (i / 10)) as! u8;
        kbuf[2] = (48 + (i % 10)) as! u8;
        assert(config_snapshot::set_entry(full, kbuf[..], "v") == 0);
    }
    assert(config_snapshot::set_entry(full, "k99", "v") == 3);
    assert(config_snapshot::snapshot_diagnostic(0) == "ok");
    assert(config_snapshot::snapshot_diagnostic(2) == "empty_snapshot");
    assert(config_snapshot::snapshot_diagnostic(3) == "invalid_entry");
    print("E2E OK");
}
