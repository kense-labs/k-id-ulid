# 有限域契约验证

- 实现提交 `f9c8eb3558cb04d1a7afd49f233f72bede1a8f7f`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 [ULID 规范](https://github.com/ulid/spec) 编解码 48 位毫秒和十字节随机段，解析接受大小写，拒绝非法字母和溢出。generate 使用 K 标准库 random_bytes，固定熵接口供可重现输入。未实现同毫秒单调递增，未证明熵质量。
- [独立判据及枚举](model.k) 生成 135 个观察值，期望为真的有 35 个，为假的有 100 个。
- 输入边界为九个时间戳、五种离线生成的熵序列及三种长度，以大整数整体拆分为独立编码表，核对文本、逆转换和失败保留。端到端另测固定样例、非法首位、长度及系统熵往返。
- 契约文件 SHA-256 为 `7a4b9333c06714590ac77ea8e38bb9818c1707e71551223eb931f9794b8c413a`。

## 结果

```text
states: 269 generated, 135 distinct, 0 left on queue, depth 2
actions (times enabled): Done=134 Evaluate=134
VERDICT: PASS
states: 271 generated, 136 distinct, 0 left on queue, depth 2
actions (times enabled): Done=135 Evaluate=135
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `millis > 281474976710655` 改为 `millis >= 281474976710655` 后，第 105 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
