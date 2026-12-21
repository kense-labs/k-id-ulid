# 有序文本标识接口草案

建议导入名为 `id_ulid`。以下为讨论用伪签名，未承诺 K ABI。

```text
encode_ulid(input, options) -> Result
ulid_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 标识参数与数据源，首个夹具使用「为有序文本标识构造最小有效标识参数与数据源，调用 encode_ulid。对照组覆盖固定输入和两种数据长度」 |
| 成功 | 返回标识或采样结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。熵源或输入不足时不返回伪造结果 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## v0.3.0 新增接口

- `is_valid(src: const u8[:]) -> bool`: 校验 26 字符 Crockford Base32 ULID 文本。
- `to_bytes(id: Id, out: u8[:]) -> bool` / `from_bytes(src: const u8[:], out: Id&) -> bool`: 16 字节大端二进制编码与解码。
- `compare(a: Id, b: Id) -> i64`: 按字典序比较两个 ULID（-1 / 0 / 1）。
- `increment_random(id: Id&) -> bool`: 单调递增 80 位随机负载，溢出时返回 false。
