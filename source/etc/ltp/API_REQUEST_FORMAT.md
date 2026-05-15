# LTP Cloud API 请求格式说明

## 📋 当前实现

### 请求格式

根据 LTP API 的 OpenAPI 规范，请求体应该是**直接的字符串数组**：

```json
["句子1", "句子2", "句子3"]
```

**不是**：
```json
{
  "": ["句子1", "句子2"]  // ❌ 错误格式
}
```

### 代码实现

#### 单个句子分析

```d
CloudAnalysisResult analyze(string sentence) {
    // 构建请求数据 - 直接是字符串数组
    JSONValue[] sentences;
    sentences ~= JSONValue(sentence);
    
    JSONValue requestBody = JSONValue(sentences);
    // 结果: ["我爱北京"]
    
    string response = sendPostRequest(requestBody);
    // ...
}
```

#### 批量分析

```d
CloudAnalysisResult[] analyzeBatch(string[] sentences) {
    // 构建请求数据 - 直接是字符串数组
    JSONValue[] jsonSentences;
    foreach (sentence; sentences) {
        jsonSentences ~= JSONValue(sentence);
    }
    
    JSONValue requestBody = JSONValue(jsonSentences);
    // 结果: ["句子1", "句子2", "句子3"]
    
    string response = sendPostRequest(requestBody);
    // ...
}
```

## 🔍 API 规范

### OpenAPI 定义

```json
{
  "paths": {
    "/api": {
      "post": {
        "requestBody": {
          "content": {
            "application/json": {
              "schema": {
                "items": {
                  "type": "string"
                },
                "type": "array",
                "title": "Sentences",
                "default": ["他叫汤姆去拿外衣。"]
              }
            }
          }
        }
      }
    }
  }
}
```

### 关键点

- **类型**: `array`
- **元素类型**: `string`
- **示例**: `["他叫汤姆去拿外衣。"]`

## 📊 完整示例

### 请求

```http
POST https://ltp-ltp.hf.space/api HTTP/1.1
Content-Type: application/json

["我爱北京天安门", "杜甫在北京大学教书"]
```

### 响应

```json
[
  {
    "text": "我爱北京天安门",
    "words": [
      {
        "id": 0,
        "text": "我",
        "pos": "r",
        "offset": 0,
        "length": 1,
        "parent": 1,
        "relation": "SBV",
        "roles": [],
        "parents": []
      },
      {
        "id": 1,
        "text": "爱",
        "pos": "v",
        "offset": 1,
        "length": 1,
        "parent": -1,
        "relation": "HED",
        "roles": [],
        "parents": []
      },
      {
        "id": 2,
        "text": "北京",
        "pos": "ns",
        "offset": 2,
        "length": 2,
        "parent": 1,
        "relation": "VOB",
        "roles": [],
        "parents": []
      },
      {
        "id": 3,
        "text": "天安门",
        "pos": "ns",
        "offset": 4,
        "length": 3,
        "parent": 2,
        "relation": "COO",
        "roles": [],
        "parents": []
      }
    ],
    "nes": [
      {
        "text": "北京",
        "ne": "Ns",
        "offset": 2,
        "length": 2
      },
      {
        "text": "天安门",
        "ne": "Ns",
        "offset": 4,
        "length": 3
      }
    ]
  },
  {
    "text": "杜甫在北京大学教书",
    "words": [...],
    "nes": [...]
  }
]
```

## ⚠️ 常见错误

### 错误 1: 包装在对象中

```d
// ❌ 错误
JSONValue requestBody;
requestBody[""] = JSONValue(sentences);
// 生成: {"":["句子"]}

// ✅ 正确
JSONValue requestBody = JSONValue(sentences);
// 生成: ["句子"]
```

### 错误 2: 单个字符串而非数组

```d
// ❌ 错误
JSONValue requestBody = JSONValue("句子");
// 生成: "句子"

// ✅ 正确
JSONValue[] sentences = [JSONValue("句子")];
JSONValue requestBody = JSONValue(sentences);
// 生成: ["句子"]
```

## 🔧 调试技巧

### 打印请求体

```d
import std.stdio;
import std.json;

JSONValue[] sentences = [JSONValue("测试句子")];
JSONValue requestBody = JSONValue(sentences);

writeln("请求体: ", requestBody.toString());
// 输出: ["测试句子"]
```

### 验证格式

```d
// 检查是否为数组
assert(requestBody.type == JSONType.array);

// 检查元素是否为字符串
foreach (item; requestBody.array) {
    assert(item.type == JSONType.string);
}
```

## 📝 历史变更

### 之前的错误实现

```d
// ❌ 旧代码（已修正）
JSONValue requestBody;
requestBody[""] = JSONValue(sentences);
```

**问题**: 
- 生成了 `{"":["句子"]}` 格式
- API 无法识别
- 导致请求失败

### 现在的正确实现

```d
// ✅ 新代码
JSONValue requestBody = JSONValue(sentences);
```

**优势**:
- 符合 OpenAPI 规范
- 直接传递数组
- API 正常响应

## 🎯 总结

| 项目 | 格式 |
|------|------|
| **请求体** | `["句子1", "句子2"]` |
| **Content-Type** | `application/json` |
| **HTTP 方法** | `POST` |
| **API 端点** | `https://ltp-ltp.hf.space/api` |
| **响应格式** | JSON 数组，每个元素包含 `text`, `words`, `nes` |

**关键**: 请求体必须是**直接的字符串数组**，不要包装在对象中！
