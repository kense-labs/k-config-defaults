# 有限域契约验证

- 实现提交 `94122dcdad5e86fd33873ffe924c8b65f4662a38`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为为缺失的点分键追加零层默认值，保留显式空串和已有来源。重复注入相同默认值不改变已有项，零层值冲突或默认层非法时原配置和新增数保持不变。不展开变量或递归结构。
- [独立判据及枚举](model.k) 生成 192 个观察值，期望为真的有 64 个，为假的有 128 个。
- 输入边界为三个键的全部现有项和默认项子集、三种有效性，对照位集核对每键值、层号、行号和新增计数。端到端另测空集、冲突原子性、重复执行和独立配置。
- 契约文件 SHA-256 为 `29fa78177d8b5f16d9131fa2fc54d8fd19ca273cccc1c09268c31cb258ca59c8`。

## 结果

```text
states: 383 generated, 192 distinct, 0 left on queue, depth 2
actions (times enabled): Done=191 Evaluate=191
VERDICT: PASS
states: 385 generated, 193 distinct, 0 left on queue, depth 2
actions (times enabled): Done=192 Evaluate=192
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if lookup(rows, defaults[j].key[..]) < 0 {` 改为 `if lookup(rows, defaults[j].key[..]) <= 0 {` 后，第 27 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
