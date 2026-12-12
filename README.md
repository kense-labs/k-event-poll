# k-event-poll

K1082 · 描述符轮询 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

单线程轮询最多 64 个借用的网络句柄，按槽位消费本次就绪快照。批次只与原注册表配对，调用者负责句柄寿命。未验证多线程竞争与系统调度延迟。

## 使用与验证

在消费项目运行 `k add kense-labs/k-event-poll` 和 `k lock`，然后在源码中使用 `import event_poll;`。

[实现](event_poll.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四槽全部 16 种就绪集合与 16 种撤销重注册集合，以集合差独立判定交付和票号，检查二次消费为空、描述符不变。真实双套接字与反复撤销见端到端测试。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
