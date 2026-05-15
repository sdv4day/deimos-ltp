# LTP 统一接口设计文档

## 📋 概述

为了在本地分析器（`LTPAnalyzer`）和云端分析器（`LTPAnalyzerCloud`）之间实现代码解耦和灵活切换，我们设计了统一的 `ILTPAnalyzer` 接口。

## 🎯 设计目标

1. **统一接口**：两种分析器提供相同的方法签名
2. **灵活切换**：通过接口引用轻松切换实现
3. **结果标准化**：返回统一的 `UnifiedAnalysisResult` 格式
4. **向后兼容**：保留原有的具体类方法

## 🏗️ 架构设计

```
┌─────────────────────────────┐
│   ILTPAnalyzer (接口)        │
│                             │
│ + analyze(sentence)         │──► UnifiedAnalysisResult
│ + analyzeBatch(sentences)   │──► UnifiedAnalysisResult[]
│ + analyzerType()            │──► string ("local" / "cloud")
└─────────────────────────────┘
           ▲                    ▲
           │                    │
    implements          implements
           │                    │
┌──────────────────┐  ┌────────────────────┐
│  LTPAnalyzer     │  │ LTPAnalyzerCloud   │
│                  │  │                    │
│ + analyzeLocal() │  │ + analyzeCloud()   │
│ + analyzeBatch-  │  │ + analyzeBatch-    │
│     Local()      │  │     Cloud()        │
└──────────────────┘  └────────────────────┘
```

## 📦 核心组件

### 1. ILTPAnalyzer 接口

**文件**: `source/etc/ltp/iface.d`

```d
interface ILTPAnalyzer {
    /// 分析单个句子
    UnifiedAnalysisResult analyze(string sentence);
    
    /// 批量分析多个句子
    UnifiedAnalysisResult[] analyzeBatch(string[] sentences);
    
    /// 获取分析器类型标识
    string analyzerType();
}
```

### 2. UnifiedAnalysisResult 结构

统一的结果格式，兼容本地和云端：

```d
struct UnifiedAnalysisResult {
    string text;                      // 原始文本
    UnifiedWord[] words;              // 分词结果（统一格式）
    UnifiedNamedEntity[] entities;    // 命名实体
    
    // 便捷方法
    string[] getWords();              // 获取分词数组
    string[] getPOS();                // 获取词性数组
    JSONValue toJSON();               // 转换为 JSON
}
```

### 3. UnifiedWord 结构

统一的词语信息：

```d
struct UnifiedWord {
    string text;              // 词语文本
    string pos;               // 词性标签（可选）
    string entity;            // 实体标签（可选，本地）
    int offset;               // 偏移量（可选，云端）
    int length;               // 长度（可选，云端）
    int parent;               // 依存父节点（可选，云端）
    string relation;          // 依存关系（可选，云端）
    
    static UnifiedWord fromLocal(...);   // 从本地结果构建
    static UnifiedWord fromCloud(T)(T);  // 从云端结果转换
}
```

### 4. UnifiedNamedEntity 结构

统一的命名实体：

```d
struct UnifiedNamedEntity {
    string text;              // 实体文本
    string type;              // 实体类型（如 "Ns", "Ni"）
    int offset;               // 偏移量
    int length;               // 长度
}
```

## 🔧 实现细节

### LTPAnalyzer（本地）

**原有方法重命名**：
- `analyze()` → `analyzeLocal()` - 返回 `AnalysisResult`
- `analyzeBatch()` → `analyzeBatchLocal()` - 返回 `AnalysisResult[]`

**新增接口实现**：
```d
override UnifiedAnalysisResult analyze(string sentence) {
    AnalysisResult localResult = this.analyzeLocal(sentence);
    // 转换为统一格式
    UnifiedAnalysisResult unified;
    unified.text = localResult.input;
    // ... 转换逻辑
    return unified;
}

override UnifiedAnalysisResult[] analyzeBatch(string[] sentences) {
    // 调用接口方法（内部会调用 analyzeLocal）
    UnifiedAnalysisResult[] results;
    foreach (sentence; sentences) {
        if (sentence.length > 0) {
            results ~= this.analyze(sentence);
        }
    }
    return results;
}

override string analyzerType() {
    return "local";
}
```

**特殊处理**：
- 本地 NER 使用 BIO 标注，需要提取完整实体
- 实现了 `extractNamedEntities()` 辅助方法

### LTPAnalyzerCloud（云端）

**原有方法重命名**：
- `analyze()` → `analyzeCloud()` - 返回 `CloudAnalysisResult`
- `analyzeBatch()` → `analyzeBatchCloud()` - 返回 `CloudAnalysisResult[]`

**新增接口实现**：
```d
override UnifiedAnalysisResult analyze(string sentence) {
    CloudAnalysisResult cloudResult = this.analyzeCloud(sentence);
    // 转换为统一格式
    UnifiedAnalysisResult unified;
    unified.text = cloudResult.text;
    // ... 转换逻辑
    return unified;
}

override string analyzerType() {
    return "cloud";
}
```

## 💡 使用示例

### 1. 直接使用具体类

```d
import etc.ltp.analyzer;

// 本地分析器
auto localAnalyzer = new LTPAnalyzer("model");
auto localResult = localAnalyzer.analyzeLocal("我爱北京");
writeln(localResult.cws.words);  // 访问本地特有字段
```

### 2. 使用统一接口

```d
import etc.ltp.iface;
import etc.ltp.analyzer;

// 通过接口引用
ILTPAnalyzer analyzer = new LTPAnalyzer("model");
UnifiedAnalysisResult result = analyzer.analyze("我爱北京");

writeln(result.words.length);     // 统一访问方式
writeln(result.getWords().join("/"));  // "我/爱/北京"
```

### 3. 灵活切换实现

```d
import etc.ltp.iface;
import etc.ltp.analyzer;
import etc.ltp.ltpcloud;

ILTPAnalyzer createAnalyzer(bool useCloud) {
    if (useCloud) {
        auto cloud = new LTPAnalyzerCloud();
        cloud.setProxy("http://proxy:8080");
        return cloud;
    } else {
        return new LTPAnalyzer("model");
    }
}

void main() {
    // 根据配置选择分析器
    auto analyzer = createAnalyzer(false);  // 或 true
    
    writeln("使用 ", analyzer.analyzerType(), " 分析器");
    
    auto result = analyzer.analyze("清华大学位于北京");
    writeln("分词数: ", result.words.length);
    writeln("实体数: ", result.entities.length);
}
```

### 4. 批量分析

```d
string[] sentences = ["第一句", "第二句", "第三句"];

ILTPAnalyzer analyzer = new LTPAnalyzer("model");
UnifiedAnalysisResult[] results = analyzer.analyzeBatch(sentences);

foreach (i, result; results) {
    writefln("%d. %s - %d 个词", 
        i+1, result.text, result.words.length);
}
```

## 🔄 数据转换流程

### 本地 → 统一

```
AnalysisResult (本地)
  ├─ CWSResult.words ──────┐
  ├─ POSResult.pos ────────┼──► UnifiedWord[]
  └─ NERResult.entities ───┘
  
NERResult.entities (BIO) ──► extractNamedEntities() ──► UnifiedNamedEntity[]
```

### 云端 → 统一

```
CloudAnalysisResult (云端)
  ├─ CloudWord[] ────────────────► UnifiedWord[]
  │   ├─ text, pos, offset       │   ├─ text, pos, offset
  │   ├─ length, parent          │   ├─ length, parent
  │   └─ relation                │   └─ relation
  └─ CloudNE[] ──────────────────► UnifiedNamedEntity[]
      ├─ text, ne, offset        │   ├─ text, type, offset
      └─ length                  │   └─ length
```

## ✅ 优势

1. **代码解耦**：业务逻辑不依赖具体实现
2. **易于测试**：可以 mock 接口进行测试
3. **灵活扩展**：可以轻松添加新的分析器实现
4. **统一访问**：相同的 API 访问不同后端
5. **向后兼容**：保留原有方法，不影响现有代码

## ⚠️ 注意事项

1. **性能差异**：
   - 本地分析器：快速，无需网络
   - 云端分析器：需要网络连接，可能有延迟

2. **功能差异**：
   - 本地：CWS + POS + NER（BIO 标注）
   - 云端：CWS + POS + NER + 依存句法 + SRL

3. **结果格式**：
   - 统一接口只包含通用字段
   - 如需访问特定功能，使用具体类的方法

4. **线程安全**：
   - 本地分析器：每个线程应使用独立实例
   - 云端分析器：可以共享实例（HTTP 请求是独立的）

## 📝 迁移指南

### 从旧代码迁移

**之前**：
```d
auto analyzer = new LTPAnalyzer("model");
auto result = analyzer.analyze("我爱北京");
writeln(result.cws.words);
```

**之后（推荐）**：
```d
ILTPAnalyzer analyzer = new LTPAnalyzer("model");
UnifiedAnalysisResult result = analyzer.analyze("我爱北京");
writeln(result.getWords());  // 统一访问方式

// 或者继续使用本地特有功能
auto localResult = (cast(LTPAnalyzer)analyzer).analyzeLocal("我爱北京");
writeln(localResult.cws.words);
```

## 🚀 未来扩展

可以添加更多分析器实现：
- `LTPAnalyzerGPU` - GPU 加速版本
- `LTPAnalyzerHybrid` - 混合模式（本地+云端）
- `LTPAnalyzerMock` - 用于测试的模拟实现

所有实现只需遵循 `ILTPAnalyzer` 接口即可无缝集成。
