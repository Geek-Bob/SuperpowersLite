# 图表规范与示例

ASCII 框图（布局原型、架构图、组件树）与 Mermaid 图表（流程、时序、状态、实体关系、跨端 DTO）的语法和示例。分工：**spec** 用布局原型（ASCII）+ 流程 / 状态（Mermaid）；**design** 用架构图 / 组件树（flowchart）、时序、实体关系（erDiagram）、跨端 DTO（classDiagram）。ASCII 架构图 / 组件树用于交互讨论——正式文档里只有 spec 的 UI 布局原型保留 ASCII，其余结构图一律转 Mermaid。什么时候用图、每张图承担什么，见 [spec-guide.md](spec-guide.md) 与 [design-guide.md](design-guide.md)。

## ASCII 框图

交互讨论阶段用。框线字符：`─ │ ┌ ┐ └ ┘ ├ ┤ ┬ ┴ ┼`

### UI 布局原型

每个页面必须有一张。标注核心交互区域。多状态 UI 画出关键状态差异。

```
┌─────────────────────────────────────────┐
│            ⚡ 系统登录                    │
├─────────────────────────────────────────┤
│                                          │
│  ┌─ 用户名 ──────────────────────────┐  │
│  │ 请输入用户名                        │  │
│  └────────────────────────────────────┘  │
│                                          │
│  ┌─ 密码 ────────────────────────────┐  │
│  │ ••••••••                   👁️     │  │
│  └────────────────────────────────────┘  │
│                                          │
│  ☐ 记住密码                              │
│  ┌────────────────────────────────────┐  │
│  │            登  录                   │  │
│  └────────────────────────────────────┘  │
│                                          │
│  还没有账号？立即注册 →                   │
└─────────────────────────────────────────┘
```

### 架构图（交互讨论用；design 正式文档用 flowchart）

标注模块名、端口、数据流向。箭头表达调用方向。

```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│   API        │────▶│   用户服务    │────▶│   PostgreSQL │
│   Gateway    │     │   :3001      │     │  用户库       │
│   :8080      │     └──────┬───────┘     └──────────────┘
└──────┬───────┘            │
       │            ┌───────┴───────┐     ┌──────────────┐
       └───────────▶│   订单服务     │────▶│   PostgreSQL │
                    │   :3002      │     │  订单库       │
                    └───────────────┘     └──────────────┘
```

### 组件树（交互讨论用；design 正式文档用 flowchart）

层级缩进表达包含/依赖关系。

```
App
├── Header
│   ├── Logo
│   └── NavMenu
├── Main
│   └── Router
│       ├── HomePage
│       └── AboutPage
└── Footer
```

## Mermaid 图表

直接嵌入 markdown 代码块，GitHub 原生渲染。

### flowchart

流程、架构图、组件树都用它：节点是步骤 / 模块 / 组件，箭头是走向 / 依赖 / 包含。

```mermaid
flowchart TD
    A[用户打开页面] --> B{有缓存凭据?}
    B -->|是| C[自动填充表单]
    B -->|否| D[显示空白表单]
    C --> E[点击登录]
    D --> E
    E --> F{字段为空?}
    F -->|是| G[红色边框 + 抖动]
    G --> E
    F -->|否| H[登录成功]
    H --> I{记住密码?}
    I -->|是| J[存入 localStorage]
    I -->|否| K[清除 localStorage]
```

### sequenceDiagram

```mermaid
sequenceDiagram
    participant U as 用户
    participant B as 浏览器
    participant S as 服务器

    U->>B: 点击登录
    B->>S: POST /api/login
    alt 成功
        S-->>B: 200 {token}
        B->>U: 跳转首页
    else 失败
        S-->>B: 失败响应
        B->>U: 显示错误提示
    end
```

### stateDiagram

```mermaid
stateDiagram-v2
    [*] --> 空白表单
    空白表单 --> 填写中: 用户输入
    填写中 --> 验证中: 点击登录
    验证中 --> 错误态: 字段为空
    验证中 --> 成功态: 验证通过
    错误态 --> 填写中: 抖动结束
    成功态 --> [*]
```

### erDiagram

实体关系（design §5 数据设计用）：实体框里写字段名与键约束（PK / FK / UK），关系线标基数；写不下的语义约束与索引意图写表。列类型与迁移写法不写（归实现），图中的类型只表语义。

```mermaid
erDiagram
    USER ||--o{ ORDER : 下单
    ORDER ||--|{ ORDER_ITEM : 包含
    PRODUCT ||--o{ ORDER_ITEM : 被购买
    USER {
        guid Id PK
        string Email UK
    }
    ORDER {
        guid Id PK
        guid UserId FK
        string Status
    }
    ORDER_ITEM {
        guid Id PK
        guid OrderId FK
        guid ProductId FK
        int Quantity
    }
    PRODUCT {
        guid Id PK
    }
```

### classDiagram

**design §4 的跨端 Request/Response DTO 与计划层 Layer 0 的模块契约都用它**——完整契约一次表达：类型、字段、方法签名与依赖关系。design 只画 §4 的 Request/Response DTO，不画内部模块接口签名。

```mermaid
classDiagram
    class IUser {
        +string id
        +string name
        +string email
        +string role
    }
    class Result~T~ {
        +boolean success
        +T data
        +string error
    }
    class IUserRepository {
        +findById(id: string) Promise~IUser~
        +create(data: CreateUserDTO) Promise~Result~IUser~~
    }
    class IUserService {
        +getUser(id: string) Promise~Result~IUser~~
        +createUser(data) Promise~Result~IUser~~
    }
    IUserRepository ..> IUser : 返回
    IUserService ..> Result : 返回
    IUserService ..> IUser : 返回
    IUserService ..> IUserRepository : 依赖
```

## 跨端契约示例

**契约表（前后端分离项目必填）：**

| Endpoint | Method | Request | Response |
|----------|--------|---------|----------|
| `/api/users` | GET | — | `UserResponse` |
| `/api/users` | POST | `CreateUserRequest` | `UserResponse` |

**Request / Response DTO 用 classDiagram 定义（字段 + 类型）：**

```mermaid
classDiagram
    class CreateUserRequest {
        +string name
        +string email
    }
    class UserResponse {
        +guid id
        +string name
        +string email
    }
```
