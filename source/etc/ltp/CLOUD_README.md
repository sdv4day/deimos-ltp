# LTP 在线分析器 (LTPAnalyzerCloud)

## 📋 概述

`LTPAnalyzerCloud` 提供通过 HTTP API 访问在线 LTP 服务的功能，无需本地安装模型文件。

**API 地址**: https://ltp-ltp.hf.space/api  
**OpenAPI 文档**: https://ltp-ltp.hf.space/openapi.json

## 🎯 特性

- ✅ **在线服务**: 无需下载模型，即时使用
- ✅ **完整功能**: 分词、词性标注、依存句法、命名实体识别、语义角色标注
- ✅ **批量处理**: 支持一次分析多个句子
- ✅ **代理支持**: 可配置 HTTP 代理
- ✅ **JSON 输出**: 结构化结果，易于集成

## 📖 快速开始

### 基本用法

```d
import std.stdio;
import etc.ltp.ltpcloud;

void main() {
    // 创建在线分析器
    auto analyzer = new LTPAnalyzerCloud();
    
    // 分析单个句子
    auto result = analyzer.analyze("我爱北京天安门");
    
    // 访问分词结果
    foreach (word; result.words) {
        writeln(word.text, " / ", word.pos);
    }
    
    // 访问命名实体
    foreach (ne; result.nes) {
        writeln(ne.text, " - ", ne.ne);
    }
}
```

### 批量分析

```d
string[] sentences = [
    "他叫汤姆去拿外衣。",
    "我喜欢学习自然语言处理。"
];

auto results = analyzer.analyzeBatch(sentences);

foreach (i, result; results) {
    writeln("句子 ", i + 1, ": ", result.text);
    foreach (word; result.words) {
        write(word.text, " ");
    }
    writeln();
}
```

### 设置代理

```d
// 设置 HTTP 代理
analyzer.setProxy("http://127.0.0.1:7890");

// 清除代理
analyzer.clearProxy();
```

### JSON 输出

```d
import std.json;

auto result = analyzer.analyze("杜甫在北京大学教书");
JSONValue json = result.toJSON();
writeln(json.toString());
```

输出示例：
```json
{
  "text": "杜甫在北京大学教书",
  "words": [
    {"id": 0, "text": "杜甫", "pos": "nh", "parent": 3, "relation": "SBV"},
    {"id": 1, "text": "在", "pos": "p", "parent": 3, "relation": "ADV"},
    {"id": 2, "text": "北京大学", "pos": "ni", "parent": 1, "relation": "POB"},
    {"id": 3, "text": "教书", "pos": "v", "parent": -1, "relation": "HED"}
  ],
  "nes": [
    {"text": "杜甫", "ne": "Nh", "offset": 0, "length": 2},
    {"text": "北京大学", "ne": "Ni", "offset": 2, "length": 4}
  ]
}
```

## 🔧 API 参考

### LTPAnalyzerCloud 类

#### 构造函数

```d
this(string apiUrl = "https://ltp-ltp.hf.space/api", double timeout = 30.0)
```

**参数**:
- `apiUrl`: LTP API 地址
- `timeout`: 请求超时时间（秒）

#### analyze

```d
CloudAnalysisResult analyze(string sentence)
```

分析单个句子。

**参数**:
- `sentence`: 待分析的中文句子

**返回**:
- `CloudAnalysisResult`: 包含完整分析结果

**异常**:
- `Exception`: 网络请求失败或 API 错误

#### analyzeBatch

```d
CloudAnalysisResult[] analyzeBatch(string[] sentences)
```

批量分析多个句子。

**参数**:
- `sentences`: 句子数组

**返回**:
- `CloudAnalysisResult[]`: 每个句子的分析结果

#### setProxy

```d
void setProxy(string proxyUrl)
```

设置 HTTP 代理。

**参数**:
- `proxyUrl`: 代理地址（如 "http://127.0.0.1:7890"）

#### clearProxy

```d
void clearProxy()
```

清除代理设置。

#### setTimeout

```d
void setTimeout(double seconds)
```

设置超时时间。

**参数**:
- `seconds`: 超时时间（秒）

### CloudAnalysisResult 结构

```d
struct CloudAnalysisResult {
    string text;              // 原始文本
    CloudWord[] words;        // 分词结果
    CloudNE[] nes;            // 命名实体
    
    JSONValue toJSON();       // 转换为 JSON
}
```

### CloudWord 结构

```d
struct CloudWord {
    int id;                   // 词语 ID
    string text;              // 词语文本
    string pos;               // 词性标签
    int offset;               // 在原文中的偏移量
    int length;               // 词语长度
    int parent;               // 依存父节点 ID
    string relation;          // 依存关系
    CloudSRLRole[] roles;     // 语义角色
    CloudParent[] parents;    // 父节点列表
    
    POSTag getPOSTag();       // 获取词性枚举
    JSONValue toJSON();       // 转换为 JSON
}
```

### CloudNE 结构

```d
struct CloudNE {
    string text;              // 实体文本
    string ne;                // 实体类型（Nh/Ni/Ns）
    int offset;               // 偏移量
    int length;               // 长度
    
    JSONValue toJSON();       // 转换为 JSON
}
```

**实体类型**:
- `Nh`: 人名
- `Ni`: 机构名
- `Ns`: 地名

### CloudSRLRole 结构

```d
struct CloudSRLRole {
    string text;              // 角色文本
    string type;              // 角色类型（ARG0/ARG1/ADV等）
    int offset;               // 偏移量
    int length;               // 长度
    
    JSONValue toJSON();       // 转换为 JSON
}
```

### CloudParent 结构

```d
struct CloudParent {
    int parent;               // 父节点 ID
    string relate;            // 关系类型
    
    JSONValue toJSON();       // 转换为 JSON
}
```

## 💡 实用示例

### 示例 1: 提取所有名词

```d
import etc.ltp.postags;

auto result = analyzer.analyze("美丽的北京是一座历史悠久的城市");

writeln("名词:");
foreach (word; result.words) {
    auto pos = word.getPOSTag();
    if (POSTagHelper.isNoun(pos)) {
        writeln("  ", word.text, " (", POSTagHelper.description(pos), ")");
    }
}
```

### 示例 2: 提取命名实体

```d
auto result = analyzer.analyze("杜甫在北京大学教书");

writeln("命名实体:");
foreach (ne; result.nes) {
    string entityType;
    switch (ne.ne) {
        case "Nh": entityType = "人名"; break;
        case "Ni": entityType = "机构名"; break;
        case "Ns": entityType = "地名"; break;
        default: entityType = "其他"; break;
    }
    writeln("  ", ne.text, " - ", entityType);
}
```

### 示例 3: 分析依存关系

```d
auto result = analyzer.analyze("我爱北京");

writeln("依存关系:");
foreach (word; result.words) {
    if (word.parent >= 0 && word.parent < result.words.length) {
        writeln(format("%s --%s--> %s",
            result.words[word.parent].text,
            word.relation,
            word.text
        ));
    } else {
        writeln(format("%s <--根节点--", word.text));
    }
}
```

输出：
```
我 <--根节点--
爱 --SBV--> 我
北京 --VOB--> 爱
```

## ⚠️ 注意事项

### 1. 编译要求

需要链接 curl 库：

```bash
# Linux/macOS
ldc2 test.d -L-lcurl

# Windows (需要安装 curl)
ldc2 test.d -Lcurl.lib
```

或使用 dub 配置：

```json
{
    "libs": ["curl"]
}
```

### 2. 网络要求

- 需要互联网连接
- API 服务可能有限流
- 建议设置合理的超时时间

### 3. 性能考虑

- 在线分析比本地模型慢
- 批量分析比逐个分析高效
- 考虑缓存常用结果

### 4. 错误处理

```d
try {
    auto result = analyzer.analyze("测试文本");
} catch (Exception e) {
    writeln("分析失败: ", e.msg);
    // 可能的原因：
    // - 网络连接问题
    // - API 服务不可用
    // - 超时
}
```

## 🔗 相关资源

- [LTP 官方文档](https://ltp.ai/docs/)
- [LTP HuggingFace Space](https://ltp-ltp.hf.space/)
- [OpenAPI 规范](https://ltp-ltp.hf.space/openapi.json)
- [std.net.curl 文档](https://dlang.org/phobos/std_net_curl.html)

## 📝 与本地版本对比

| 特性 | 本地版 (LTPAnalyzer) | 云端版 (LTPAnalyzerCloud) |
|------|---------------------|--------------------------|
| 模型加载 | 需要 (~12秒) | 不需要 |
| 内存占用 | 高 (~220MB) | 低 |
| 分析速度 | 快 | 取决于网络 |
| 离线使用 | ✅ 支持 | ❌ 需要网络 |
| 模型更新 | 手动 | 自动 |
| 并发限制 | 无 | 可能有 |
| 适用场景 | 大批量、离线 | 小规模、即时 |

## 🎓 最佳实践

1. **选择合适的版本**:
   - 大批量处理 → 使用本地版
   - 偶尔使用 → 使用云端版
   - 混合使用 → 根据场景选择

2. **错误处理**:
   ```d
   try {
       auto result = analyzer.analyze(text);
       // 处理结果
   } catch (Exception e) {
       // 降级到本地版本或重试
       writeln("云端分析失败，使用本地版本");
   }
   ```

3. **批量优化**:
   ```d
   // ✅ 推荐：批量发送
   auto results = analyzer.analyzeBatch(sentences);
   
   // ❌ 不推荐：逐个发送
   foreach (sentence; sentences) {
       auto result = analyzer.analyze(sentence);  // 多次网络请求
   }
   ```

4. **代理配置**:
   ```d
   // 在中国大陆使用时可能需要代理
   analyzer.setProxy("http://127.0.0.1:7890");
   ```
