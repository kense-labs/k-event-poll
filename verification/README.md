# 有限域契约验证

- 实现提交 `fb6e558a8efd0e76c5a964e737d6c1ae145538ed`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为单线程轮询最多 64 个借用的网络句柄，按槽位消费本次就绪快照。批次只与原注册表配对，调用者负责句柄寿命。未验证多线程竞争与系统调度延迟。
- [独立判据及枚举](model.k) 生成 256 个观察值，期望为真的有 175 个，为假的有 81 个。
- 输入边界为四槽全部 16 种就绪集合与 16 种撤销重注册集合，以集合差独立判定交付和票号，检查二次消费为空、描述符不变。真实双套接字与反复撤销见端到端测试。
- 契约文件 SHA-256 为 `8a1c03d38d0a68b1ab785ce4fd12b900600cfb0992e82ca602aea3c7adc21733`。

## 结果

```text
states: 511 generated, 256 distinct, 0 left on queue, depth 2
actions (times enabled): Done=255 Evaluate=255
VERDICT: PASS
states: 513 generated, 257 distinct, 0 left on queue, depth 2
actions (times enabled): Done=256 Evaluate=256
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `t == s.stamps[slot]` 改为 `t > 0` 后，第 17 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
