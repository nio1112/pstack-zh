# 功能映射示例

为 Benny 可能复现的每项用户可见功能建立映射。操控应用前先阅读相关章节。从用户角度描述映射。内部实现和当前代码路径留到运行时查明，不要在此写死。

将本文件复制到 `.cursor/automations/benny/` 之外，例如 `.cursor/benny/feature-map.md`，将 `control.feature_map_path` 指向该副本。更新工具包时不得覆盖它。

## 单个功能模板

### 功能名称：`<feature name>`

用一句话描述用户能看到的用途：`<one-line user-visible purpose>`

#### 用户如何进入

- 点击路径：`<screen> -> <menu, tab, or panel> -> <control>`
- 键盘快捷键：`<shortcut or none>`

#### 操控适配器如何操作

- 使用 `<adapter action>`，传入 `<inputs>`，应得到 `<visible result>`。
- 重置：`<how the adapter returns to a fresh state>`。

#### 稳定的选择器

- 角色和无障碍名称：`<role and accessible name>`
- ARIA 关系：`<ARIA relationship>`
- 组件或按用途命名的数据属性：`<data-component or purpose-named data attribute>`

绝不依赖生成的 CSS 或 StyleX 类名、动态哈希、子节点索引或易变的 DOM 位置。

#### 要测试的状态

- 默认、悬停、可见焦点、激活、禁用
- 加载中、空、错误
- 已选中、已打开、已展开
- 相关的功能特有变体：`<relevant feature-specific variants>`

标明不适用的状态。

#### 前置条件与设置

- 认证：`<account state>`
- 数据：`<fixture>`
- 权限：`<role>`
- 开关：`<flag or none>`
- 服务：`<required availability>`

#### 证据与交叉核验

- 截图（应用身份、功能和可区分问题的状态）：`<app identity, feature, and discriminating state>`
- 视频（进入路径、交互和最终状态）：`<entry path, interaction, and final state>`
- 交叉核验（用于确认界面的只读状态或值）：`<read-only state or value that confirms the UI>`

#### 注意事项

- 已知死路或错误界面：`<known dead end or wrong surface>`
- 安全的等效环境替换：`<safe environment translation>`

## 虚构示例

以下功能属于一款虚构的任务应用，仅供举例，并不是 Benny 要求必须具备的功能。

### 登录

让用户进入任务应用。

#### 用户如何进入

- 打开应用，选择 `Sign in`。无快捷键。

#### 操控适配器如何操作

- 依次执行 `open_app`、`click Sign in`、`fill credentials` 和 `click Continue`，应打开条目列表。
- 退出登录并清除临时会话以重置。

#### 稳定的选择器

- 按钮 `Sign in`，文本框 `Email` 和 `Password`，`data-component="sign-in-form"`

#### 要测试的状态

- 默认、可见焦点、提交中、禁用、加载中、错误

#### 前置条件与设置

- 临时账号，认证服务可用

#### 证据与交叉核验

- 录制从首页到条目列表的过程。以只读方式检查会话状态。

#### 注意事项

- 营销页不是正确界面。认证服务缺失会导致受阻。

### 条目列表和详情

让用户浏览条目并打开其中一个。

#### 用户如何进入

- 打开 `Items` 选项卡，选择其中一行。

#### 操控适配器如何操作

- 执行 `select_tab Items` 和 `click <fixture item>`，应打开对应详情。
- 关闭详情并清除选中状态以重置。

#### 稳定的选择器

- 名为 `Items` 的选项卡及列表，以测试夹具命名的行，`data-component="item-detail"`

#### 要测试的状态

- 加载中、空、错误、已选中、已打开、已展开

#### 前置条件与设置

- 有名称的测试条目、读取权限、可用的条目服务

#### 证据与交叉核验

- 展示所选条目和匹配的详情标题。检查选中条目 ID。

#### 注意事项

- 搜索结果看起来可能很像，但走的是另一条路径。

### 条目编辑器

让用户创建或编辑条目。

#### 用户如何进入

- 在详情中选择 `Edit`，或在列表中选择 `New item`。

#### 操控适配器如何操作

- 执行 `click Edit`、`fill <field>` 和 `click Save`，应更新详情。
- 恢复测试夹具以重置。

#### 稳定的选择器

- 按钮 `Edit`、`New item`、`Save`，表单 `Item editor`，与标签关联的字段

#### 要测试的状态

- 默认、可见焦点、已修改未保存、验证中、禁用、保存中、错误、成功

#### 前置条件与设置

- 可编辑的测试夹具、写入权限、可用的保存服务

#### 证据与交叉核验

- 展示从字段修改到详情更新的全过程。以只读方式检查已存储的条目值。

#### 注意事项

- 不要注入表单状态。只读详情字段不是编辑器。

### 设置

让用户更改个人偏好。

#### 用户如何进入

- 打开个人资料菜单，选择 `Settings`。

#### 操控适配器如何操作

- 执行 `open_menu Profile`、`click Settings` 和 `toggle <preference>`，应更新对应控件。
- 恢复起始偏好以重置。

#### 稳定的选择器

- 按钮 `Profile`、菜单项 `Settings`、区域 `Settings`、按用途命名的偏好属性

#### 要测试的状态

- 关闭、打开、已选中、可见焦点、禁用、加载中、错误

#### 前置条件与设置

- 已登录的测试账号、已知的偏好设置、可用的偏好服务

#### 证据与交叉核验

- 展示菜单路径和最终控件状态。以只读方式检查偏好值。

#### 注意事项

- 操作系统设置属于另一个界面。

## 完整性核对清单

- 每个可复现的用户可见功能都单独成节。
- 每节都注明用户操作路径、适配器操作和重置方式。
- 选择器使用角色、名称、ARIA、稳定的组件标识或按用途命名的属性。
- 没有选择器使用自动生成的类名或 DOM 位置。
- 覆盖了相关的交互、加载、空、错误、选中和展开状态。
- 已明确认证、测试夹具、权限、开关和服务。
- 已明确截图、视频及底层交叉核验的要求。
- 已列出错误界面、死路和安全的等效环境替换方案。
- 实现细节留到运行时再查明。
