namespace config_snapshot_core;

import std;

fn fnv1a_step(h: u64, data: const u8[:]) -> u64 {
    var acc = h;
    for i in data.len {
        acc ^= data[i] as u64;
        acc *= 1099511628211;
    }
    return acc;
}

fn cmp_bytes(a: const u8[:], b: const u8[:]) -> i64 {
    let n = min(a.len, b.len);
    for i in n {
        if a[i] < b[i] {
            return -1;
        }
        if a[i] > b[i] {
            return 1;
        }
    }
    if a.len < b.len {
        return -1;
    }
    if a.len > b.len {
        return 1;
    }
    return 0;
}
