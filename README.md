# k-config-defaults

K0210 · 默认值注入 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

为缺失的点分键追加零层默认值，保留显式空串和已有来源。重复注入相同默认值不改变已有项，零层值冲突或默认层非法时原配置和新增数保持不变。不展开变量或递归结构。

## 架构与安装

公开接口与实现位于 [`config_defaults.k`](config_defaults.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import config_defaults;`：

```sh
k add kense-labs/k-config-defaults --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](config_defaults.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：三个键的全部现有项和默认项子集、三种有效性，对照位集核对每键值、层号、行号和新增计数。端到端另测空集、冲突原子性、重复执行和独立配置。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
