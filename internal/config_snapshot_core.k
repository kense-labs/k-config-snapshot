namespace config_snapshot_core;

import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn fnv1a_step(h: u64, data: const u8[:]) -> u64 {
    var acc = h;
    for i in data.len {
        acc ^= data[i];
        acc *= 1099511628211;
    }
    return acc;
}

inline fn cmp_bytes(a: const u8[:], b: const u8[:]) -> i64 {
    let n = min(a.len, b.len);
    for i in n {
        if _k_at(a[..], i) < _k_at(b[..], i) {
            return -1;
        }
        if _k_at(a[..], i) > _k_at(b[..], i) {
            return 1;
        }
    }
    return if a.len < b.len { -1 } else if a.len > b.len { 1 } else { 0 };
}
