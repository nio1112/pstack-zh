# 分派表示例

将本文件复制到 `.cursor/automations/benny/` 以外，例如 `.cursor/benny/routing.md`，替换所有占位符。让 `routing.map_path` 指向该副本。更新工具包时不得覆盖它。

分诊技能将此文件作为数据使用。分派需要来自报告或原因追踪的证据。仅匹配关键词并不足够。

```yaml
routes:
  - name: "billing-example"
    match:
      product_areas:
        - "billing-area-placeholder"
      code_paths:
        - "billing-code-path-placeholder"
      error_signatures:
        - "billing-error-placeholder"
    destination:
      slack_channel: "billing-channel-placeholder"
      tracker_team: "billing-team-placeholder"
    owners:
      - "billing-owner-placeholder"
    allow_feature_owner_ping: false

  - name: "desktop-example"
    match:
      product_areas:
        - "desktop-area-placeholder"
      code_paths:
        - "desktop-code-path-placeholder"
      error_signatures:
        - "desktop-error-placeholder"
    destination:
      slack_channel: "desktop-channel-placeholder"
      tracker_team: "desktop-team-placeholder"
    owners:
      - "desktop-owner-placeholder"
    allow_feature_owner_ping: false

fallback:
  destination: ""
  owners: []
  allow_feature_owner_ping: false

ping_policy:
  default: "off"
  allow:
    - "configured-feature-owner"
    - "confirmed-regression-author"
  deny:
    - "broad-on-call-group"
    - "unverified-owner"
```

## 规则

- 除非有一个团队会接收所有未匹配的报告，否则 `fallback.destination` 留空。
- 使用稳定的产品领域、代码路径和错误特征。
- 公开的副本中不要包含私密数据。
- 不要将真实的用户或频道 ID 粘贴到将要发布的示例中。
- 在目标团队同意之前，保持功能负责人提醒关闭。
- 转交是告知报告人该去哪里。自动化任务绝不跨频道转发。
