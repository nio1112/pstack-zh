# TypeScript 常用模式

以下是 `SKILL.md` 中各项规则的代码示例。背后的原则并不依赖具体编程语言。参见 **type-system-discipline** 和 **boundary-discipline** 原则技能。

## 品牌类型

给基础类型加上专属标记，避免混用。只在边界校验一次。下游代码信任该类型。

```ts
type AgentId = string & { readonly __brand: "AgentId" };

function isAgentId(input: string): input is AgentId {
  return isUUID(input);
}

function parseAgentId(input: string): AgentId {
  if (!isAgentId(input)) throw new Error(`Invalid agent id: ${input}`);
  return input;
}

function focusAgent(id: AgentId): void {
  /* 输入已经过验证，可信 */
}
```

沿用 `readonly __brand: 'X'` 的写法。不要另创约定。

## 可辨识联合类型

用字面量判别字段为变体建模。所有变体共用同一个判别字段名，但各变体在该字段上的值互不相同，因此无法表示不可能的组合。

```ts
// 不推荐。布尔值加可选字段会放任相互矛盾的状态存在。
type DiffState = { loading: boolean; diff?: GitDiff; error?: string };

// 推荐。只能表示有效状态。
type DiffState =
  | { kind: "loading" }
  | { kind: "ready"; diff: GitDiff }
  | { kind: "error"; error: string };
```

选定一个判别字段名（`kind`、`type`、`tag`），始终用同一个。

## 构造式建模

用本身就合法的组成部分构造类型，而不是先选一个宽松类型，再用运行时检查来限制它。

用可变长度元组表示非空数组：

```ts
type NonEmpty<T> = [T, ...T[]];

// 不推荐：使用 T[]，每个调用方都得重复检查长度
function pickWinner(entries: string[]): string {
  if (entries.length === 0) throw new Error("no entries");
  return entries[Math.floor(Math.random() * entries.length)];
}

// 推荐：这种类型的值不可能为空数组
function pickWinner(entries: NonEmpty<string>): string {
  return entries[Math.floor(Math.random() * entries.length)];
}
```

收到普通的 `T[]` 时，用守卫收窄一次。此后，类型本身就能传递“非空”这一事实：

```ts
const isNonEmpty = <T>(arr: T[]): arr is NonEmpty<T> => arr.length > 0;
```

用成对的元素表示偶数长度：

```ts
type Pairs<T> = [T, T][];
```

用起点加时长表示时间区间：

```ts
// 不推荐：只靠注释维护不变量
type TimeRange = { start: Date; end: Date }; // start <= end

// 推荐：不能直接写出起止颠倒的区间；需要时再推导终点
type TimeRange = { start: Date; durationMs: number };
```

让 `durationMs` 保持普通数值类型。只有当原始数字可能被误传到需要时长的地方时，才为它加上品牌标记（参见“品牌类型”），不要一概而论。先选择能让错误状态无法构造的表示方式，再在此基础上提供需要的读取方式（例如 `pairs.flat()`、辅助函数 `rangeEnd()`）。

## 保证操作始终有定义的最简类型

不要把所有类型都收紧。只要每项操作对所有合法输入都有定义，就保留 `T[]`：

```ts
const sum = (xs: number[]) => xs.reduce((a, b) => a + b, 0); // [] 的和为 0，没有问题
```

如果宽松的类型迫使你在使用点向编译器作出不实保证，就该收紧类型。典型迹象是 `!`、`arr[0] as T`，以及抛出“不应该发生”的异常：

```ts
// 不推荐：有些输入并无有效结果，却瞒过了编译器
function newestSession(sessions: Session[]): Session {
  return sessions.at(0)!;
}

// 推荐：收紧输入类型，就不再需要断言
function newestSession(sessions: NonEmpty<Session>): Session {
  return sessions[0];
}
```

还可以放宽返回值类型，改成 `Session | undefined`。这样得到的函数签名也能覆盖所有输入。

## 优先用 `unknown` 而非 `any`

外部数据始终视为 `unknown`。先收窄类型再使用。

```ts
// 不推荐
function handle(input: any) {
  return input.foo.bar;
}

// 推荐
function handle(input: unknown) {
  if (typeof input === "object" && input !== null && "foo" in input) {
    // 已收窄类型，由编译器检查属性访问
  }
}
```

外部来源包括 RPC 载荷、`JSON.parse`、`postMessage`、进程间通信（IPC）、文件内容、环境变量、数据库查询结果。

## 优先使用模式定义，再考虑手写类型守卫

为外部数据逐个属性编写类型守卫之前，先查找仓库已有的运行时模式库和模式定义。让一份模式定义负责校验，再从它推导 TypeScript 类型。不要同时维护模式定义、重复的接口和类型守卫，以免三者逐渐不一致。

```ts
import { z } from "zod";

const UserSchema = z.object({
  id: z.string().uuid(),
  role: z.enum(["admin", "member"]),
});

type User = z.infer<typeof UserSchema>;

function parseUser(input: unknown): User {
  return UserSchema.parse(input);
}
```

如果失败是预期分支之一，用 `safeParse`。仓库使用其他模式库时，使用对应的类型推导辅助工具。不要为了一个守卫引入新的模式库依赖。这条规则优先采用代码库已经信任的模式系统。

## 不用 `as` 做类型断言

每个 `as` 都有可能导致运行时崩溃。只有类型系统已经验证过声明的条件，才能做类型断言。

```ts
import { z } from "zod";

// 不推荐
const user = data as User;

// 不推荐
function isUser(data: unknown): data is User {
  return typeof data === "object" && data !== null && "id" in data;
}

// 推荐
const userSchema = z.object({ id: z.string(), name: z.string() });
type User = z.infer<typeof userSchema>;

function parseUser(data: unknown): User {
  return userSchema.parse(data);
}
```

如果先有类型，就用校验器所要证明的类型为它添加类型注解。这样，如果校验器只验证了部分类型要求，编译器就会拒绝它。把下面对象中的 `name` 去掉，赋值就无法通过编译。

```ts
type User = { id: string; name: string };

const userSchema: z.ZodType<User> = z.object({ id: z.string(), name: z.string() });
```

重构现有代码以移除 `as` 时，先查清 TypeScript 为什么无法推导类型：

- 缺少判别字段：加上一个，改用可辨识联合类型。
- 源类型过宽（例如 `Record<string, unknown>`）：收窄它。
- 边界处没有类型：用负责定义数据形态的模式来解析。仅当没有现成模式时才新增。
- 确实难以表达：使用品牌类型或 `satisfies`。

## 类型收窄的优先顺序

从首选到最后手段，依次为：

1. **对可辨识联合类型使用 switch 或 if。** 编译器自动收窄。
2. **`in` 运算符。** `"key" in obj` 会把类型收窄到包含该键的变体。
3. **`typeof` / `instanceof`。** 分别适用于基础类型和类实例。
4. **自定义类型守卫。** 以上方式不够用时再考虑。
5. **`as` 类型断言。** 仅在完成校验后使用。

```ts
function area(s: Shape): number {
  if ("radius" in s) return Math.PI * s.radius ** 2; // 已收窄为圆形
  return s.width * s.height; // 已收窄为矩形
}
```

## 类型守卫

守卫必须真正验证它声明的条件。不实的守卫比 `as` 更糟。

```ts
function isCircle(s: Shape): s is Shape & { kind: "circle" } {
  return s.kind === "circle";
}
```

能用判别字段收窄类型时，优先用它。

## 穷尽检查

在默认分支中，将判别对象赋给一个 `never` 类型的局部变量。

```ts
// 返回值的 switch
function area(s: Shape): number {
  switch (s.kind) {
    case "circle":
      return Math.PI * s.radius ** 2;
    case "rect":
      return s.width * s.height;
    default: {
      const _exhaustive: never = s;
      return _exhaustive;
    }
  }
}

// 不返回值的 switch
function handle(s: Shape): void {
  switch (s.kind) {
    case "circle":
      drawCircle(s);
      break;
    case "rect":
      drawRect(s);
      break;
    default: {
      const _exhaustive: never = s;
      void _exhaustive;
    }
  }
}
```

需要返回值的 switch 用 return 写法，纯语句型 switch 用 void 写法。

## 优先用 `satisfies` 而非 `as`

`satisfies` 校验值，但不会拓宽字面量类型。

```ts
// 不推荐。会拓宽类型，丢失字面量类型。
const config = { theme: "dark", cols: 3 } as Config;

// 推荐。既能校验，又能保留字面量类型。
const config = { theme: "dark", cols: 3 } satisfies Config;
// config.theme 的类型是 "dark"（字面量），不是 string
```

## 边界校验

只在数据进入系统的地方校验一次。内部信任类型。参见 **boundary-discipline** 原则技能。

- **传输格式**（proto、JSON-RPC）：解析时使用 `ignoreUnknownFields`，这样具备前向兼容性的改动就不会破坏旧客户端。
- **持久化的 JSON：** 给数据块标注版本，解析时用 try/catch 捕获错误。
- **不要在调用链深处重复校验。**

## 从模式定义推导类型

如果 `.proto`、OpenAPI 规范、GraphQL 模式或数据库迁移已经定义了某种数据形态，就从生成的类型中推导，不要重复定义。

```ts
// 不推荐。重复定义数据形态，模式变更后容易与之不一致。
type CheckSummary = {
  totalCount: number;
  checks: { name: string; status: string }[];
};
function renderChecks(s: CheckSummary) {
  /* ... */
}

// 推荐。从根据模式生成的类型推导。
import type { ChecksMessage } from "<generated module>";
function renderChecks(s: Pick<ChecksMessage, "totalCount" | "checks">) {
  /* ... */
}
```

编写新接口前，先考虑 `Pick`、`Omit`、`Parameters`、`ReturnType`、`Awaited`、`typeof`。

## 对象参数

```ts
// 不推荐。交换两个参数后仍能通过编译。
openFile(uri, {
  startLineNumber: 10,
  startColumn: 1,
  endLineNumber: 10,
  endColumn: 1,
});

// 推荐。与参数顺序无关，含义一目了然。
openFile({
  uri,
  selection: {
    startLineNumber: 10,
    startColumn: 1,
    endLineNumber: 10,
    endColumn: 1,
  },
});
```

热点路径不采用这种做法，包括逐帧渲染、分词器、解析器，以及任何需要重视内存分配开销的高频循环。
