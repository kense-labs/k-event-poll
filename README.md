# k-event-poll

K1082 · 描述符轮询 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

单线程轮询最多 64 个借用的网络句柄，按槽位消费本次就绪快照。批次只与原注册表配对，调用者负责句柄寿命。未验证多线程竞争与系统调度延迟。

## 架构与安装

公开接口与实现位于 [`event_poll.k`](event_poll.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import event_poll;`：

```sh
k add kense-labs/k-event-poll --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](event_poll.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：四槽全部 16 种就绪集合与 16 种撤销重注册集合，以集合差独立判定交付和票号，检查二次消费为空、描述符不变。真实双套接字与反复撤销见端到端测试。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
