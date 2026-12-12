# 差量同步接口草案

建议导入名为 `transfer_rsync`。以下为讨论用伪签名，未承诺 K ABI。

```text
compute_delta(input, options) -> Result
rsync_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 内容与传输目标，首个夹具使用「为差量同步构造最小有效内容与传输目标，调用 compute_delta。对照组覆盖零字节、分块传输与中断恢复」 |
| 成功 | 返回进度及完整性结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。校验失败不能标为完成 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
