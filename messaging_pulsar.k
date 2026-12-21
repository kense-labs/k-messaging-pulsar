namespace messaging_pulsar;
import std;
import .internal.messaging_pulsar_core;

// Sub mode: 0=Exclusive, 1=Shared, 2=Failover, 3=Key_Shared
struct ConsumeDecision {
    ok:               bool = false,
    rc:               i64  = 0,
    is_active_reader: bool = false,
    queue_permits:    i64  = 0,
}

inline fn pulsar_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_pulsar_topic_uri"; }
    if rc == 2 { return "invalid_subscription_mode_or_queue"; }
    if rc == 3 { return "consumer_busy_exclusive_subscription"; }
    return "unknown_pulsar_error";
}

inline fn consume(
    topic_uri:        const u8[:],
    sub_mode:         i64,
    active_consumers: i64,
    receiver_queue:   i64,
) -> ConsumeDecision {
    if !messaging_pulsar_core::valid_pulsar_topic(topic_uri) {
        return ConsumeDecision { ok: false, rc: 1, .. };
    }
    if sub_mode < 0 || sub_mode > 3 || active_consumers < 0 || receiver_queue < 1 {
        return ConsumeDecision { ok: false, rc: 2, .. };
    }
    if sub_mode == 0 && active_consumers >= 1 {
        return ConsumeDecision { ok: false, rc: 3, .. };
    }
    // In Failover (2), additional consumers attach as standby (not active reader)
    let reader = !(sub_mode == 2 && active_consumers >= 1);
    return ConsumeDecision { ok: true, rc: 0, is_active_reader: reader, queue_permits: receiver_queue };
}
