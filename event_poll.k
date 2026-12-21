namespace event_poll;
import std;
import net;
import os;
root struct Set {
    fds: i64[64] = [0; 64], stamps: i64[64] = [0; 64], serial: i64 = 0,
}
root struct Batch { tickets: i64[64] = [0; 64], }
inline fn watch(s: Set&, slot: i64, fd: i64) -> i64 {
    if slot < 0 || slot >= 64 || fd <= 0 || s.serial == 9223372036854775807 { return -1; }
    for i in 64 { if i != slot && s.fds[i] == fd { return -1; } }
    s.serial += 1; s.fds[slot] = fd; s.stamps[slot] = s.serial; return s.serial;
}
inline fn revoke(s: Set&, slot: i64, ticket: i64) -> bool {
    if slot < 0 || slot >= 64 || ticket <= 0 || s.stamps[slot] != ticket { return false; }
    s.fds[slot] = 0; s.stamps[slot] = 0; return true;
}
inline fn consume(s: Set&, b: Batch&, slot: i64) -> i64 {
    if slot < 0 || slot >= 64 { return 0; }
    let t = b.tickets[slot]; b.tickets[slot] = 0;
    if t == s.stamps[slot] { return t; } return 0;
}
inline fn poll_fds(s: Set&, timeout: i64, b: Batch&) -> i64 {
    if timeout < 0 || timeout > 60000 { return -2; }
    let start = clock_ns();
    loop {
        var batch = Batch { .. }; var n = 0; var active = false;
        for i in 64 {
            if s.fds[i] == 0 { continue; }
            active = true; let rc = net::poll_read(s.fds[i], 0);
            if rc < 0 { return -3; }
            if rc == 1 { batch.tickets[i] = s.stamps[i]; n += 1; }
        }
        if n > 0 || !active || clock_ns() - start >= timeout * 1000000 { b.tickets = batch.tickets; return n; }
        sleep_ms(1);
    }
}
inline fn poll_diagnostic(rc: i64) -> const u8[:] {
    if rc == -1 { return "invalid registration"; } if rc == -2 { return "invalid timeout"; } if rc == -3 { return "poll failed"; } return "ok";
}
