import std;
import messaging_pulsar from "..";

fn main() {
    // 01: Exclusive with 0 active, Shared with 2 active, Failover standby
    let r1 = messaging_pulsar::consume("persistent://t1/ns1/orders", 0, 0, 100);
    assert(r1.ok && r1.is_active_reader && r1.queue_permits == 100);
    let r2 = messaging_pulsar::consume("persistent://t1/ns1/orders", 1, 2, 50);
    assert(r2.ok && r2.is_active_reader);
    let r3 = messaging_pulsar::consume("non-persistent://t1/ns1/ev", 2, 1, 50);
    assert(r3.ok && !r3.is_active_reader);

    // 02: diagnostics for Exclusive busy, bad topic URI, invalid mode
    let e1 = messaging_pulsar::consume("persistent://t1/ns1/orders", 0, 1, 100);
    assert(!e1.ok && e1.rc == 3 && messaging_pulsar::pulsar_diagnostic(e1.rc) == "consumer_busy_exclusive_subscription");
    let e2 = messaging_pulsar::consume("bad://t1/ns1/orders", 1, 0, 100);
    assert(!e2.ok && e2.rc == 1 && messaging_pulsar::pulsar_diagnostic(e2.rc) == "invalid_pulsar_topic_uri");
    let e3 = messaging_pulsar::consume("persistent://t1/ns1/orders", 5, 0, 100);
    assert(!e3.ok && e3.rc == 2 && messaging_pulsar::pulsar_diagnostic(e3.rc) == "invalid_subscription_mode_or_queue");

    // 03: Key_Shared mode
    let r4 = messaging_pulsar::consume("persistent://t1/ns1/orders", 3, 3, 64);
    assert(r4.ok && r4.is_active_reader);
    // diagnostic coverage
    assert(messaging_pulsar::pulsar_diagnostic(0) == "ok");
    assert(messaging_pulsar::pulsar_diagnostic(1) == "invalid_pulsar_topic_uri");
    assert(messaging_pulsar::pulsar_diagnostic(2) == "invalid_subscription_mode_or_queue");
    assert(messaging_pulsar::pulsar_diagnostic(3) == "consumer_busy_exclusive_subscription");
    assert(messaging_pulsar::pulsar_diagnostic(99) == "unknown_pulsar_error");
    assert(messaging_pulsar::pulsar_diagnostic(-1) == "unknown_pulsar_error");
    print("E2E OK");
}
