import std;
import config_snapshot from "..";

fn main() {
    var s1 = config_snapshot::Snapshot { .. };
    assert(config_snapshot::set_entry(s1, "port", "8080") == 0);
    assert(config_snapshot::set_entry(s1, "host", "127.0.0.1") == 0);
    assert(config_snapshot::freeze_config(s1) == 0 && s1.frozen && s1.digest != 0);

    // Different insertion order produces identical canonical digest
    var s2 = config_snapshot::Snapshot { .. };
    assert(config_snapshot::set_entry(s2, "host", "127.0.0.1") == 0);
    assert(config_snapshot::set_entry(s2, "port", "8080") == 0);
    assert(config_snapshot::freeze_config(s2) == 0 && s2.digest == s1.digest);

    // Mutation after freeze rejected
    let rc_m = config_snapshot::set_entry(s1, "host", "0.0.0.0");
    assert(rc_m == 1 && config_snapshot::snapshot_diagnostic(rc_m) == "already_frozen");
    assert(s1.items[0].val[..] == "127.0.0.1");
    print("E2E OK");
}
