namespace config_snapshot;

import std;
import .internal.config_snapshot_core;

struct SnapItem {
    key: u8[..31] = "",
    val: u8[..63] = "",
}

struct Snapshot {
    items:  SnapItem[16] = [SnapItem { .. }; 16],
    count:  i64          = 0,
    frozen: bool         = false,
    digest: u64          = 0,
}

inline fn snapshot_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "already_frozen";
    }
    if rc == 2 {
        return "empty_snapshot";
    }
    return "invalid_entry";
}

inline fn is_frozen(snap: Snapshot&) -> bool {
    return snap.frozen;
}

inline fn get_entry(snap: Snapshot&, key: const u8[:]) -> const u8[:], bool {
    for i in snap.count {
        if snap.items[(i) & 15].key[..] == key {
            return snap.items[(i) & 15].val[..], true;
        }
    }
    return "", false;
}

inline fn has_entry(snap: Snapshot&, key: const u8[:]) -> bool {
    for i in snap.count {
        if snap.items[(i) & 15].key[..] == key {
            return true;
        }
    }
    return false;
}

inline fn snapshots_equal(a: Snapshot&, b: Snapshot&) -> bool {
    return a.frozen && b.frozen && a.count == b.count && a.digest == b.digest;
}

inline fn set_entry(snap: Snapshot&, key: const u8[:], val: const u8[:]) -> i64 {
    if snap.frozen {
        return 1;
    }
    if key.len == 0 || key.len > 31 || val.len > 63 {
        return 3;
    }
    for i in snap.count {
        if snap.items[(i) & 15].key[..] == key {
            snap.items[(i) & 15].val = val;
            return 0;
        }
    }
    if snap.count >= 16 {
        return 3;
    }
    snap.items[(snap.count) & 15] = SnapItem { key: key, val: val };
    snap.count += 1;
    return 0;
}

fn freeze_config(snap: Snapshot&) -> i64 {
    if snap.frozen {
        return 1;
    }
    if snap.count == 0 {
        return 2;
    }
    // Insertion sort by key for canonical order-independent digest
    for i in 1..snap.count {
        var j = i;
        while j > 0 && config_snapshot_core::cmp_bytes(snap.items[(j - 1) & 15].key[..], snap.items[(j) & 15].key[..]) > 0 {
            let tmp = snap.items[(j - 1) & 15];
            snap.items[(j - 1) & 15] = snap.items[(j) & 15];
            snap.items[(j) & 15] = tmp;
            j -= 1;
        }
    }
    var h: u64 = 14695981039346656037;
    for i in snap.count {
        h = config_snapshot_core::fnv1a_step(h, snap.items[(i) & 15].key[..]);
        h = config_snapshot_core::fnv1a_step(h, "=");
        h = config_snapshot_core::fnv1a_step(h, snap.items[(i) & 15].val[..]);
        h = config_snapshot_core::fnv1a_step(h, "\n");
    }
    snap.digest = h;
    snap.frozen = true;
    return 0;
}
