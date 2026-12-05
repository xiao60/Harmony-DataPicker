# birthdate-picker · 出生日期选择器（HarmonyOS HAR）

从 yuu App 的 `common` 模块中抽出的「出生年份 / 出生月份」选择字段，已解除对宿主项目的依赖，可作为 HAR 被任意 ArkTS（状态管理 V2）项目引用。

## 一、模块内容

```
harmony-birthdate-picker/
├── Index.ets                         # 对外入口
├── oh-package.json5
├── build-profile.json5
├── hvigorfile.ts
└── src/main/
    ├── ets/components/
    │   ├── BirthDateStyles.ets       # 常量、类型、工具函数
    │   ├── BirthYearField.ets        # 年份字段 + 滚轮弹窗
    │   └── BirthMonthField.ets       # 月份字段 + 12 宫格弹窗
    └── resources/
        ├── base / en_US / zh_CN / zh_TW
        └── element/string.json       # 资源名统一带 bdp_ 前缀，避免与宿主冲突
```

## 二、接入方式

### 1. 在工程根 `build-profile.json5` 注册模块

```json5
{
  "modules": [
    { "name": "phone", "srcPath": "./product/phone", "targets": [...] },
    { "name": "birthdate-picker", "srcPath": "../harmony-birthdate-picker" }
  ]
}
```

> `srcPath` 指向本目录；如果放在工程内（如 `libs/birthdate-picker`），改成相对路径即可。

### 2. 在使用方模块的 `oh-package.json5` 添加依赖

```json5
{
  "dependencies": {
    "birthdate-picker": "file:../../../harmony-birthdate-picker"
  }
}
```

然后执行 `ohpm install`。

### 3. 在页面中使用

```typescript
import { BirthYearField, BirthMonthField } from 'birthdate-picker';

@Entry
@ComponentV2
struct ProfilePage {
  // 必须用同名 key 提供，字段才能回写
  @Provider('profileBirthYearFieldValue') birthYear: string = '';
  @Provider('profileBirthMonthFieldValue') birthMonth: string = '';

  build() {
    Row({ space: 8 }) {
      BirthYearField({ scene: 'profile' })
      BirthMonthField({ scene: 'profile' })
    }
  }
}
```

## 三、参数

| 参数 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| `scene` | `'profile' \| 'registration'` | `'profile'` | 决定占位符、标题和边框样式 |
| `isLoading` | `boolean` | `false` | 加载中禁用点击 |
| `lockWhenFilled` | `boolean` | `true` | 已有值后是否锁定不可改 |
| `placeholder` | `ResourceStr \| string` | `''` | 自定义占位符，空则用内置多语言文案 |
| `title` | `ResourceStr \| string` | `''` | 自定义弹窗标题 |
| `monthSuffix` | `ResourceStr \| string` | `''` | 仅月份字段：数字后缀（默认「月」，英文为空） |
| `onValueChange` | `(value: string) => void` | — | 选中后的回调（`@Event`） |

## 四、数据流

```
TextPicker / 12 宫格  ──选中──►  @Local selectedIndex
点「确认」           ──►  onConfirm(value)
                        ├─► @Consumer(...) value = value   （写回父页面 @Provider）
                        └─► onValueChange(value)           （可选回调）
```

父页面只需声明两个 `@Provider`，即可在提交时直接读取 `birthYear`、`birthMonth`。
## 五、运行截图
<img width="1265" height="1587" alt="a89325e05e7770a2cdcd4bc261210380" src="https://github.com/user-attachments/assets/33fca8c7-6bc9-46b9-9405-f494351c8ade" />
<img width="1245" height="1685" alt="678ac4896c28333f40c4896566b76326" src="https://github.com/user-attachments/assets/2383760f-3f7a-4932-98ad-961d37c27682" />



```

```
