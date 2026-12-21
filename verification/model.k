import std;
import config_snapshot from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for count in 0..4 {
        for pre_freeze in 2 {
            for post_write in 2 {
                for rev in 2 {
                    var snap = config_snapshot::Snapshot { .. };
                    if rev == 0 {
                        if count >= 1 { assert(config_snapshot::set_entry(snap, "a", "1") == 0); }
                        if count >= 2 { assert(config_snapshot::set_entry(snap, "b", "2") == 0); }
                        if count >= 3 { assert(config_snapshot::set_entry(snap, "c", "3") == 0); }
                    } else {
                        if count >= 3 { assert(config_snapshot::set_entry(snap, "c", "3") == 0); }
                        if count >= 2 { assert(config_snapshot::set_entry(snap, "b", "2") == 0); }
                        if count >= 1 { assert(config_snapshot::set_entry(snap, "a", "1") == 0); }
                    }
                    if pre_freeze == 1 {
                        let _ = config_snapshot::freeze_config(snap);
                    }
                    var expected = false;
                    var actual = false;
                    var post = false;
                    if post_write == 1 {
                        let rc = config_snapshot::set_entry(snap, "d", "4");
                        expected = !(pre_freeze == 1 && count > 0);
                        actual = rc == 0;
                        post = if expected { snap.count == count + 1 && config_snapshot::has_entry(snap, "d") } else { config_snapshot::is_frozen(snap) && snap.count == count };
                    } else {
                        let rc = config_snapshot::freeze_config(snap);
                        expected = count > 0 && pre_freeze == 0;
                        actual = rc == 0;
                        post = if expected { config_snapshot::is_frozen(snap) && snap.digest != 0 && config_snapshot::snapshots_equal(snap, snap) } else { rc != 0 };
                    }
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
