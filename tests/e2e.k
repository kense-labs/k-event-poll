import std;
import event_poll from "..";
import net;
import os;
fn main() {
    let l = net::listen_tcp("127.0.0.1", 0); assert(l > 0); defer net::close(l);
    let a = net::connect_tcp("127.0.0.1", net::local_port(l), 1000); defer net::close(a); let x = net::accept(l, 1000); defer net::close(x);
    let b = net::connect_tcp("127.0.0.1", net::local_port(l), 1000); defer net::close(b); let y = net::accept(l, 1000); defer net::close(y);
    var s = event_poll::Set { .. }; var batch = event_poll::Batch { .. };
    let one = event_poll::watch(s, 0, x); let two = event_poll::watch(s, 63, y);
    assert(one > 0 && two > 0 && event_poll::poll_fds(s, 2, batch) == 0);
    assert(net::write_all(a, "x") && net::write_all(b, "y"));
    assert(net::poll_read(x, 500) == 1 && net::poll_read(y, 500) == 1);
    let start = clock_ns(); assert(event_poll::poll_fds(s, 1000, batch) == 2 && clock_ns() - start < 1000000000);
    assert(event_poll::revoke(s, 0, one) && event_poll::watch(s, 0, x) > two);
    assert(event_poll::poll_diagnostic(event_poll::watch(s, 64, x)) == "invalid registration");
    assert(event_poll::poll_diagnostic(event_poll::poll_fds(s, -1, batch)) == "invalid timeout");
    assert(event_poll::consume(s, batch, 0) == 0 && event_poll::consume(s, batch, 63) == two && event_poll::consume(s, batch, 63) == 0);
    for j in 1000 { let t = event_poll::watch(s, 0, x); assert(event_poll::poll_fds(s, 0, batch) == 2 && event_poll::revoke(s, 0, t) && event_poll::consume(s, batch, 0) == 0); }
    print("E2E OK");
}
