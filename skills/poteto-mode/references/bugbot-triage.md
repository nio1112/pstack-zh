# Bugbot 评论分诊

用 Babysit 手册（`../playbooks/babysit.md`）处理 Bugbot 或自动评审评论时，参照本文件。目的不是默认忽略 Bugbot，而是不把每条评论都当成必须改代码的要求。

## 判断标准

先给每条 Bugbot 讨论分类，再采取行动：

- `fix`（修复）：评论指出的问题合理可信，涉及正确性、安全、隐私、数据丢失、认证授权、计费、迁移、幂等性、竞态或已交付行为。在 PR 栈中实际负责此问题的最底层 PR 修复，然后回复提交 SHA 并将讨论标为已解决。
- `dismiss`（驳回）：评论符合已经记录的低风险误报模式，且当前代码及上下文足以证明无需改动。简短说明理由，随后将讨论标为已解决。
- `ask`（询问）：评论指出新型问题、高严重性问题，涉及安全、隐私、数据，或含义不明。不要猜，询问用户。

拿不准就问。跳过一条嘈杂的代码质量建议，代价很低；漏掉真实的数据或安全缺陷，代价就很高。

## 经验模式的记录格式

今后新增模式采用以下格式，依次写明模式简称、置信度、可以跳过的条件、不可跳过的风险边界、识别用语或代码情境，以及来源（PR 或评论网址，或简短的历史说明）：

```markdown
### <short pattern name>

- Confidence: candidate | recurring | strong
- Skip when: <conditions that must be true>
- Do not skip when: <risk boundaries>
- Example signal: <phrases or code context that identify the pattern>
- Source: <PR/comment URL or short historical note>
```

只有一两个示例时用 `candidate`（候选）。实际多次核查并驳回后用 `recurring`（反复出现）。只有适用范围很窄、经过反复验证且风险低，才用 `strong`（证据充分）。

## 反复出现、可以考虑跳过的情形

### 有意调整 UI 或设计系统的视觉效果

- Confidence: candidate
- Skip when: PR 描述、截图、设计评审或邻近代码明确表明视觉改动是有意为之，Bugbot 评论也只是复述某项共享视觉默认值有变化。
- Do not skip when: 评论指向的无障碍访问、焦点可见性、键盘导航、颜色对比度或组件 API 契约，并不是该 PR 有意改变的部分。
- Example signal: 评论涉及焦点轮廓、按钮尺寸、间距或共享组件的默认外观，负责人回复「intentional」或「intended」（有意如此）。

### Bugbot 看不到 PR 栈上层或栈内的使用场景

- Confidence: candidate
- Skip when: Bugbot 将某个导出项、组件、辅助函数或文件标为未使用，但通过当前托管平台的 PR 列表及差异、栈上层的改动或 PR 上下文，能看出栈中后续 PR 正在使用它。
- Do not skip when: 当前 PR 并不在 PR 栈里、该符号属于公开 API，或无法验证上层确实使用它。
- Example signal: 评论「Exported component is never used」（导出的组件从未被使用），有人回复「used upstack」（栈上层在用）。

### 新旧实现并存时的临时重复

- Confidence: candidate
- Skip when: 为了让新路径与正在删除、替换或验证的旧路径并存，PR 有意重复少量代码。
- Do not skip when: 重复的代码影响安全、计费、数据访问、API 行为，或提取一个长期共享的抽象显然能降低风险。
- Example signal: 评论「Significant duplication」（大量重复）或「duplicated validation logic」（校验逻辑重复），但负责人解释了旧路径即将删除，或该逻辑有意在本地单独实现。

### 现有框架或组件的不变量已经覆盖告警

- Confidence: candidate
- Skip when: 当前差异或邻近代码中可见的共享组件、框架契约、类型不变量或单一事实来源，已经保证了评论担心的条件。
- Do not skip when: 不变量只是想当然的假设，没有强制约束；它依赖时序；或者跨越异步或状态边界，相关值可能出现分歧。
- Example signal: 评论说内层弹出面板缺少 max-height，但共享弹出组件已经限制了视口边界；或评论质疑值可能为空，而本地已检查的值与传入的值来自同一来源。

### 负责人明确列为后续工作或推迟的清理

- Confidence: candidate
- Skip when: PR 负责人明确表示这是已知的后续事项，当前 PR 没有使行为变差，评论也不涉及高风险领域。
- Do not skip when: 代理尚未得到负责人的意见、问题属于中高严重性的产品行为缺陷，或延后处理会让新的回归问题被合入。
- Example signal: 「I'll worry about that later」（我稍后再处理）或「we'll delete this eventually」（我们最终会把它删掉）。

### 评论自行撤回，或明确说明规则误报

- Confidence: recurring
- Skip when: 评论正文或 Bugbot 的后续回复明确表示已撤回该发现、现有实现合规或属于误报，且代理可以在本地核实有关规则。
- Do not skip when: 对高风险问题，唯一证据只是某个人说了一句「false positive」（误报），没有给出解释。
- Example signal: 文件命名规则的评论中，正文已经说明该文件符合规范。

## 默认先询问的情况

以下类别不要自动跳过，即使以往有 PR 驳回过类似意见：

- 涉及安全、隐私、认证授权、计费、数据保留、训练数据及权限边界的发现。
- 严重性高的发现。
- 涉及迁移、数据结构、幂等性、并发或跨系统行为的发现。
- 建议的修复改动很小、不改变产品意图，又能明确降低风险的评论。

历史数据表明，有时人会驳回涉及安全或数据流的评论。应将其视为具体负责人针对个案的判断，不得推广为整个团队的跳过规则。

## 近期跟进 PR 时积累的候选经验

在跟进过程中或结束后，把看起来对团队有用、但还不够成熟的新经验附在这里。经过多个 PR 验证并反复出现的模式，优先移入上面的正式分类。

### 手动重新实现浏览器的原生行为

- Confidence: candidate
- Skip when: 几乎从不跳过。若改动以手写逻辑替代浏览器原生行为（原生粘性定位 → JS 定位的克隆元素；原生滚动目标选择 → 转发滚轮或触控事件；按绘制顺序遮挡 → 遮罩或 clip-path），Bugbot 对这些代码指出的逻辑缺陷一直都确实存在。
- Do not skip when: 发现涉及这类代码的事件转发缺口（例如滚轮 deltaMode、触摸平移、边缘滚动链、点击偏移容差）、遮罩或裁剪与命中检测不一致，或观察器与 React 状态更新的时序竞态。默认应修复。
- Example signal: 「masks do not affect hit-testing」（遮罩不影响命中检测）、「overlay blocks wheel scroll」（覆盖层阻断滚轮滚动）、「ignores deltaMode」（忽略 deltaMode）、「runs in the IntersectionObserver callback before React applies state」（在 React 应用状态之前就已在 IntersectionObserver 回调中运行）。
- Source: 一个处理粘性定位遮挡的 PR，经历六轮 Bugbot 检查，约十八个发现全部修复，没有驳回。

### 契约测试是否已与文档脱节，验证成本很低，先跑测试

- Confidence: candidate
- Skip when: 绝不能跳过验证本身，因为只需要一条命令。如果某个 PR
  提交了用来锁定协议或文档措辞的契约测试（例如用正则表达式匹配
  SKILL.md、为文档措辞保存快照），而 Bugbot 声称「the test no longer
  matches the doc」（测试不再与文档匹配，或反过来），分类前先在
  PR 的最新提交上运行该测试。测试报红就是实证；测试通过，
  就有了驳回评论时可引用的具体反证。
- Do not skip when: 不适用。这是让验证更快的方法，并不是可以驳回的
  模式。越到后几轮越倾向于驳回的经验法则，在这里会误判：
  正是因为之前的修复修改了措辞，锁定文字的测试才会与之脱节。
- Example signal: 评论「Contract test omits the pre-fix wait」（契约测试遗漏修复前的等待步骤），
  对应 PR 先前的修复提交改写了被锁定的段落；在最新提交上运行测试时，
  恰好就是评论指出的那条断言失败了。
- Source: 一个锁定文档措辞的 PR 经历八轮 Bugbot 检查；虽然此前每轮都已
  修复并解决评论，第七轮指出的问题依然确实存在。

### 同一 PR 后续已修复，安全评审结论已经过时

- Confidence: candidate
- Skip when: 智能体安全评审或类似检查声称缺少授权或校验调用，而当前 PR 最新提交已明确包含该项检查及测试。通常是评审结束后，后续加固提交才补上检查。
- Do not skip when: 所引用的辅助函数对正在讨论的身份主体实际不起作用，检查晚于其要防护的副作用，或相关测试没有覆盖所声称的主体。
- Example signal: 一条 HIGH 级的「missing authorization check」（缺少授权检查）告警，但当前最新提交已在副作用发生前调用了完全对应的防护逻辑。
- Source: 一个 webhook 端点 PR，其加固提交晚于该次评审运行。

### 扩大刻意限定的错误条件，会掩盖真正的错误

- Confidence: candidate
- Skip when: 评论要求把一个限定很窄的错误条件（某个特定的
  `errno`、错误码或状态类别）放宽为兜底捕获，而原限制
  体现的是确有必要的区分。典型例子是只在遇到
  `ENOENT` 时才回退到备用依赖。「未安装可执行程序」与
  「命令已运行但失败」是不同的情况。只要退出码非零就重试，
  会把真实失败的操作（如资源不存在、授权过期、网络故障）交给备用程序再执行一次，
  最后报出备用程序的错误，反而掩盖真正的原因。
- Do not skip when: 这个窄条件漏掉了同一类别下的其他情形
  （如另一个表示「可执行程序无法使用」的错误码 `EACCES`，或另一个
  传输层故障）；未处理的路径导致数据丢失或留下不完整状态；或者重试
  既具备幂等性，又仍会向使用者呈现原始错误。
- Example signal: 「only retries when X fails with ENOENT … never tries the
  fallback even when a working Y exists」（仅当 X 因 ENOENT 失败时重试，即使 Y 可用也不尝试回退）。
  而这段代码的回退机制本来就是为了应对缺少依赖，而非操作失败。
- Source: 一个 CLI 更名的 PR，其中回退机制用于缺少可执行程序，
  而非命令运行失败。
