# 有限域契约验证

- 实现提交 `f8663be0c690a89cd0e5b662d9abaa12c37496a0`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为rsync 滚动块摘要差量同步引擎：按固定块大小计算基准指纹与目标比对，统计命中块数、字面量字节及流量节省。
- [独立判据及枚举](model.k) 生成 48 个观察值，期望为真的有 24 个，为假的有 24 个。
- 输入边界为相同/部分修改/完全不同文件、零字节输入与块大小边界 0..64 组合。
- 契约文件 SHA-256 为 `5d51b2b3839fd9b46c73f2224c61c185027603056efeb29357490a2528e3b8ab`。

## 结果

```text
states: 95 generated, 48 distinct, 0 left on queue, depth 2
actions (times enabled): Done=47 Evaluate=47
VERDICT: PASS
states: 97 generated, 49 distinct, 0 left on queue, depth 2
actions (times enabled): Done=48 Evaluate=48
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `chunk_sz < 2 || chunk_sz > 64` 改为 `chunk_sz < 3 || chunk_sz > 64` 后，第 1 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
