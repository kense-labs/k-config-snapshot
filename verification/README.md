# 有限域契约验证

- 实现提交 `a64a8954420fabddf5b4f1ba84914114da336009`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为生效配置不可变快照，冻结时按字典序规范化键并计算 FNV-1a 64 位摘要，拒绝冻结后修改或空快照。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 16 个，为假的有 16 个。
- 输入边界为覆盖不同键插入顺序（验证摘要顺序无关）、冻结后写入拒绝与空配置冻结共 24 组样本。
- 契约文件 SHA-256 为 `2265367ae1b9dbed73adde7009e3b8d0724481034ff58ac7a9a53d888607f5e7`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `let locked = snap.frozen;` 改为 `let locked = false;` 后，第 14 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
