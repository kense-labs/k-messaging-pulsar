import std;
import messaging_pulsar from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let uris = ["persistent://a/b/c", "persistent://a/b"];
    for ui in 2 {
        for mode in 4 {
            for act in 3 {
                let r = messaging_pulsar::consume(uris[ui], mode, act, 16);
                let exp = ui == 0 && !(mode == 0 && act >= 1);
                let post = if exp {
                    r.rc == 0 && r.queue_permits == 16 && r.is_active_reader == !(mode == 2 && act >= 1)
                } else {
                    r.rc != 0 && !r.is_active_reader
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
