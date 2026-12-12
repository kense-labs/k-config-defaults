# k-config-defaults

K0210 · 默认值注入 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

为缺失的点分键追加零层默认值，保留显式空串和已有来源。重复注入相同默认值不改变已有项，零层值冲突或默认层非法时原配置和新增数保持不变。不展开变量或递归结构。

## 使用与验证

在消费项目运行 `k add kense-labs/k-config-defaults` 和 `k lock`，然后在源码中使用 `import config_defaults;`。

[实现](config_defaults.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三个键的全部现有项和默认项子集、三种有效性，对照位集核对每键值、层号、行号和新增计数。端到端另测空集、冲突原子性、重复执行和独立配置。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
