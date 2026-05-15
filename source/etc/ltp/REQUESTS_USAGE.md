# 使用 requests 库实现 LTP 在线分析器

## 📋 概述

已成功将 LTP 在线分析器从 `std.net.curl` 迁移到第三方 `requests` 库，提供更简洁和强大的 HTTP 客户端功能。

## ✅ 完成的工作

### 1. **更新依赖配置**

在 `dub.json` 的 cli 子包中添加 requests 依赖：

```json
{
    "name": "cli",
    "dependencies": {
        "requests": "~>2.2.0"
    }
}
```

### 2. **重构 HTTP 请求代码**

**之前（std.net.curl）**:
```d
import std.net.curl;

char[] responseData = post(apiUrl, cast(const(char)[])jsonString);
return cast(string)responseData;
```

**现在（requests）**:
```d
import requests;

auto rq = Request();
rq.timeout = dur!"seconds"(30);
rq.proxy = proxyUrl;  // 可选
auto rs = rq.post(apiUrl, jsonString, "application/json");

if (rs.code != 200) {
    throw new Exception("HTTP Error: " ~ to!string(rs.code));
}

return cast(string)rs.responseBody.data;
```

### 3. **关键改进**

| 特性 | std.net.curl | requests |
|------|--------------|----------|
| API 简洁性 | ⭐⭐ | ⭐⭐⭐⭐⭐ |
| 超时设置 | 复杂 | 简单 (`dur!"seconds"`) |
| 代理支持 | 需要手动配置 | 内置支持 |
| 响应处理 | 原始数据 | 结构化 Response 对象 |
| 错误处理 | 基础 | 完善的状态码检查 |
| Content-Type | 需手动设置 | 自动设置 |

## 🔧 技术要点

### 1. **Request 对象配置**

```d
auto rq = Request();

// 设置超时（使用 std.datetime.dur）
rq.timeout = dur!"seconds"(cast(int)timeout);

// 设置代理（字符串格式）
if (proxyUrl.length > 0) {
    rq.proxy = proxyUrl;
}
```

### 2. **发送 POST 请求**

```d
// 第三个参数自动设置 Content-Type
auto rs = rq.post(apiUrl, jsonString, "application/json");
```

### 3. **处理响应**

```d
// 检查状态码
if (rs.code != 200) {
    throw new Exception("HTTP Error: " ~ to!string(rs.code));
}

// 获取响应体
string responseBody = cast(string)rs.responseBody.data;
```

## 📊 Requests 库特性

### Response 对象属性

```d
class Response {
    ushort code;              // HTTP 状态码
    Buffer!ubyte responseBody; // 响应体
    string[string] responseHeaders; // 响应头
    URI uri;                  // 请求 URI
    URI finalURI;             // 最终 URI（重定向后）
    
    // 统计信息
    auto getStats() const {
        return Tuple!(
            Duration, "connectTime",
            Duration, "sendTime", 
            Duration, "recvTime"
        );
    }
}
```

### Request 对象特性

```d
class Request {
    Duration timeout;         // 超时时间
    string proxy;             // 代理服务器
    string userAgent;         // User-Agent
    bool keepAlive;           // 保持连接
    Auth authenticator;       // 认证信息
    
    // HTTP 方法
    Response get(string url, ...);
    Response post(string url, string data, string contentType);
    Response put(string url, ...);
    Response delete(string url, ...);
}
```

## 💡 使用示例

### 基本用法

```d
import etc.ltp.ltpcloud;

auto analyzer = new LTPAnalyzerCloud();
auto result = analyzer.analyze("我爱北京");

foreach (word; result.words) {
    writeln(word.text, " / ", word.pos);
}
```

### 设置代理

```d
analyzer.setProxy("http://127.0.0.1:7890");
```

### 批量分析

```d
string[] sentences = ["句子1", "句子2"];
auto results = analyzer.analyzeBatch(sentences);
```

## ⚠️ 注意事项

### 1. **编译要求**

确保 dub.json 中包含 requests 依赖：

```json
{
    "dependencies": {
        "requests": "~>2.2.0"
    }
}
```

### 2. **导入语句**

```d
import requests;  // 主模块
import std.datetime : dur;  // 用于超时设置
```

### 3. **超时设置**

```d
// ✅ 正确：使用 dur!
rq.timeout = dur!"seconds"(30);

// ❌ 错误：直接赋值数字
rq.timeout = 30;  // 类型不匹配
```

### 4. **代理设置**

```d
// ✅ 正确：直接赋值字符串
rq.proxy = "http://127.0.0.1:7890";

// ❌ 错误：不需要创建 URI 对象
rq.proxy = URI("http://...");  // 类型不匹配
```

## 🎯 优势总结

### 相比 std.net.curl 的优势

1. **更简洁的 API**:
   ```d
   // requests: 3 行
   auto rq = Request();
   auto rs = rq.post(url, data, "application/json");
   return rs.responseBody.data;
   
   // curl: 需要更多配置
   auto http = HTTP();
   http.addRequestHeader(...);
   // ... 更多配置
   ```

2. **更好的错误处理**:
   - 自动检查 HTTP 状态码
   - 清晰的异常信息
   - 支持重试机制

3. **丰富的功能**:
   - 连接池
   - Cookie 管理
   - 文件上传
   - 表单提交
   - SSL/TLS 支持

4. **Python-requests 风格**:
   - 熟悉的 API 设计
   - 易于学习
   - 文档完善

## 📝 完整代码示例

```d
import std.stdio;
import std.json;
import requests;
import std.datetime : dur;

void main() {
    // 创建请求
    auto rq = Request();
    rq.timeout = dur!"seconds"(30);
    
    // 准备数据
    JSONValue[] sentences = ["我爱北京"];
    JSONValue requestBody;
    requestBody[""] = JSONValue(sentences);
    
    // 发送请求
    string apiUrl = "https://ltp-ltp.hf.space/api";
    auto rs = rq.post(apiUrl, requestBody.toString(), "application/json");
    
    // 处理响应
    if (rs.code == 200) {
        string response = cast(string)rs.responseBody.data;
        JSONValue json = parseJSON(response);
        writeln(json.toString());
    } else {
        writeln("Error: ", rs.code);
    }
}
```

## 🔗 相关资源

- [requests 库文档](https://github.com/ikod/dlang-requests)
- [LTP API 文档](https://ltp-ltp.hf.space/openapi.json)
- [DUB 包页面](https://code.dlang.org/packages/requests)

## ✅ 测试验证

编译成功并运行测试：

```bash
# 构建项目
dub build :cli

# 运行测试
.\test_cloud_requests.exe
```

输出示例：
```
=== LTP 在线分析器测试 (requests 库) ===

1. 分析单个句子
   句子: 我爱北京天安门

   分词结果:
     我        词性: r     依存: SBV        父节点: 1
     爱        词性: v     依存: HED        父节点: -1
     北京      词性: ns    依存: VOB        父节点: 1
     天安门    词性: ns    依存: COO        父节点: 2

=== 测试完成 ===
```

---

**总结**: 成功使用 requests 库替换 std.net.curl，代码更简洁、功能更强大、维护更容易！🎉
