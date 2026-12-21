# 默认值注入接口草案

建议导入名为 `config_defaults`。以下为讨论用伪签名，未承诺 K ABI。

```text
has(rows, key) -> bool
get(rows, key) -> const u8[:]
get_or(rows, key, fallback) -> const u8[:]
is_default(rows, key) -> bool
count_defaults(rows) -> i64
apply_defaults(rows, defaults, err, added) -> i64
defaults_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 配置层与字段声明，首个夹具使用「为默认值注入构造最小有效配置层与字段声明，调用 apply_defaults。对照组覆盖默认值、空文件和显式覆盖」 |
| 成功 | 返回配置结果及来源，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。同层冲突返回键路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
