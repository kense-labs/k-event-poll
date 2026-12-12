import std;
import event_poll from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for mask in 16 { for changed in 16 {
        var s = event_poll::Set { .. }; var b = event_poll::Batch { .. };
        for i in 4 {
            let t = event_poll::watch(s, i, i + 1);
            if (mask & (1 << i)) != 0 { b.tickets[i] = t; }
        } for i in 4 { let t = i + 1;
            if (changed & (1 << i)) != 0 { assert(event_poll::revoke(s, i, t)); assert(event_poll::watch(s, i, i + 1) > t); }
        }
        var valid = true; var got = 0;
        for i in 4 { let t = event_poll::consume(s, b, i); if t != 0 { got += 1 << i; valid = valid && t == i + 1; } valid = valid && event_poll::consume(s, b, i) == 0 && s.fds[i] == i + 1; }
        let want = mask & (15 - changed); law(k, want != 0, got != 0, valid && got == want); k += 1;
    } }
}
