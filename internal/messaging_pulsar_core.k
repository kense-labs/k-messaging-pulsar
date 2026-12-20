namespace messaging_pulsar_core;
import std;

// Validate "persistent://tenant/ns/topic"
fn valid_pulsar_topic(uri: const u8[:]) -> bool {
    let p1 = uri.len > 13 && uri[..13] == "persistent://";
    let p2 = uri.len > 17 && uri[..17] == "non-persistent://";
    if !p1 && !p2 { return false; }
    let off = if p1 { 13 } else { 17 };
    let rest = uri[off..];
    var slashes: i64 = 0;
    var seg_len: i64 = 0;
    for i in rest.len {
        if rest[i] == 47 {
            if seg_len == 0 { return false; }
            slashes += 1;
            seg_len = 0;
        } else {
            seg_len += 1;
        }
    }
    return slashes == 2 && seg_len > 0;
}
