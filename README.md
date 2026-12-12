# k-id-ulid

K0184 · 有序文本标识 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 [ULID 规范](https://github.com/ulid/spec) 编解码 48 位毫秒和十字节随机段，解析接受大小写，拒绝非法字母和溢出。generate 使用 K 标准库 random_bytes，固定熵接口供可重现输入。未实现同毫秒单调递增，未证明熵质量。

## 使用与验证

在消费项目运行 `k add kense-labs/k-id-ulid` 和 `k lock`，然后在源码中使用 `import id_ulid;`。

[实现](id_ulid.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

九个时间戳、五种离线生成的熵序列及三种长度，以大整数整体拆分为独立编码表，核对文本、逆转换和失败保留。端到端另测固定样例、非法首位、长度及系统熵往返。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
