# k-id-ulid

K0184 · 有序文本标识 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 [ULID 规范](https://github.com/ulid/spec) 编解码 48 位毫秒和十字节随机段，解析接受大小写，拒绝非法字母和溢出。generate 使用 K 标准库 random_bytes，固定熵接口供可重现输入。未实现同毫秒单调递增，未证明熵质量。

## 架构与安装

公开接口与实现位于 [`id_ulid.k`](id_ulid.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import id_ulid;`：

```sh
k add kense-labs/k-id-ulid --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](id_ulid.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：九个时间戳、五种离线生成的熵序列及三种长度，以大整数整体拆分为独立编码表，核对文本、逆转换和失败保留。端到端另测固定样例、非法首位、长度及系统熵往返。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
