# LTP 词性标注枚举 (POSTag)

## 📋 概述

`POSTag` 是基于 LTP 863 词性标注集的 D 语言枚举实现，提供了完整的词性标注支持。

**参考**: https://ltp.ai/docs/appendix.html

## 🎯 特性

- ✅ **27 个词性标签**: 完整覆盖 863 词性标注集
- ✅ **双向转换**: 字符串 ↔ 枚举
- ✅ **多语言描述**: 中文和英文描述
- ✅ **分类判断**: 名词、动词、形容词、虚词、专有名词等
- ✅ **类型安全**: 编译时检查，避免拼写错误

## 📖 快速开始

### 基本使用

```d
import etc.ltp.postags;

// 1. 从字符串转换为枚举
auto pos = POSTagHelper.fromString("ns");
assert(pos == POSTag.geographicalName);

// 2. 获取词性描述
string desc = POSTagHelper.description(pos);  // "地名"
string engDesc = POSTagHelper.englishDescription(pos);  // "geographical name"

// 3. 从枚举转换为字符串
string tag = POSTagHelper.toString(POSTag.verb);  // "v"

// 4. 词性分类判断
bool isNoun = POSTagHelper.isNoun(POSTag.geographicalName);  // true
bool isVerb = POSTagHelper.isVerb(POSTag.verb);  // true
bool isProper = POSTagHelper.isProperNoun(POSTag.personName);  // true
```

### 与 LTPAnalyzer 集成

```d
import std.stdio;
import etc.ltp;
import etc.ltp.postags;

void main() {
    auto analyzer = new LTPAnalyzer("model");
    auto result = analyzer.analyze("我爱北京天安门");
    
    writeln("分词和词性标注结果:");
    for (size_t i = 0; i < result.pos.words.length; i++) {
        string word = result.pos.words[i];
        string posTag = result.pos.pos[i];
        
        // 将字符串标签转换为枚举
        auto pos = POSTagHelper.fromString(posTag);
        
        writeln(format("%-8s %-4s  %-10s  %s",
            word,
            posTag,
            POSTagHelper.description(pos),
            POSTagHelper.isProperNoun(pos) ? "[专名]" : ""
        ));
    }
}
```

输出：
```
分词和词性标注结果:
我        r     代词        
爱        v     动词        
北京       ns    地名         [专名]
天安门      ns    地名         [专名]
```

## 📊 完整词性列表

### 实词 (24 个)

| 标签 | 枚举值 | 中文描述 | 英文描述 | 示例 |
|------|--------|---------|---------|------|
| a | `adjective` | 形容词 | adjective | 美丽 |
| b | `otherNounModifier` | 其他名词修饰词 | other noun-modifier | 大型, 西式 |
| c | `conjunction` | 连词 | conjunction | 和, 虽然 |
| d | `adverb` | 副词 | adverb | 很 |
| e | `exclamation` | 叹词 | exclamation | 哎 |
| g | `morpheme` | 语素 | morpheme | 茨, 甥 |
| h | `prefix` | 前缀 | prefix | 阿, 伪 |
| i | `idiom` | 成语 | idiom | 百花齐放 |
| j | `abbreviation` | 简称 | abbreviation | 公检法 |
| k | `suffix` | 后缀 | suffix | 界, 率 |
| m | `number` | 数词 | number | 一, 第一 |
| n | `noun` | 普通名词 | general noun | 苹果 |
| nd | `directionNoun` | 方位名词 | direction noun | 右侧 |
| nh | `personName` | 人名 | person name | 杜甫, 汤姆 |
| ni | `organizationName` | 机构名 | organization name | 保险公司 |
| ns | `geographicalName` | 地名 | geographical name | 北京 |
| nt | `temporalNoun` | 时间名词 | temporal noun | 近日, 明代 |
| nz | `otherProperNoun` | 其他专名 | other proper noun | 诺贝尔奖 |
| o | `onomatopoeia` | 拟声词 | onomatopoeia | 哗啦 |
| p | `preposition` | 介词 | preposition | 在, 把 |
| q | `quantity` | 量词 | quantity | 个 |
| r | `pronoun` | 代词 | pronoun | 我们 |
| v | `verb` | 动词 | verb | 跑, 学习 |
| u | `auxiliary` | 助词 | auxiliary | 的, 地 |

### 其他 (4 个)

| 标签 | 枚举值 | 中文描述 | 英文描述 | 示例 |
|------|--------|---------|---------|------|
| wp | `punctuation` | 标点符号 | punctuation | ，。！ |
| ws | `foreignWords` | 外来词 | foreign words | CPU |
| x | `nonLexeme` | 非语素字 | non-lexeme | 萄, 翱 |
| z | `descriptiveWords` | 状态词 | descriptive words | 瑟瑟，匆匆 |

## 🔧 API 参考

### POSTagHelper 静态方法

#### fromString
```d
static POSTag fromString(string tag)
```
从字符串标签转换为枚举值。

**参数**:
- `tag`: 词性标签字符串（如 "n", "v", "ns"）

**返回**: 对应的 `POSTag` 枚举值

**示例**:
```d
auto pos = POSTagHelper.fromString("ns");
assert(pos == POSTag.geographicalName);
```

#### toString
```d
static string toString(POSTag pos)
```
将枚举值转换为字符串标签。

**参数**:
- `pos`: `POSTag` 枚举值

**返回**: 词性标签字符串

**示例**:
```d
string tag = POSTagHelper.toString(POSTag.verb);
assert(tag == "v");
```

#### description
```d
static string description(POSTag pos)
```
获取词性的中文描述。

**返回**: 中文描述字符串

**示例**:
```d
string desc = POSTagHelper.description(POSTag.geographicalName);
assert(desc == "地名");
```

#### englishDescription
```d
static string englishDescription(POSTag pos)
```
获取词性的英文描述。

**返回**: 英文描述字符串

#### isNoun
```d
static bool isNoun(POSTag pos)
```
判断是否为名词类词性（包括普通名词、专有名词等）。

**返回**: 如果是名词类返回 `true`

**包含的词性**: `n`, `nd`, `nh`, `ni`, `ns`, `nt`, `nz`

#### isVerb
```d
static bool isVerb(POSTag pos)
```
判断是否为动词类词性。

**返回**: 如果是动词返回 `true`

#### isAdjective
```d
static bool isAdjective(POSTag pos)
```
判断是否为形容词类词性。

**返回**: 如果是形容词类返回 `true`

**包含的词性**: `a`, `z`

#### isFunctionWord
```d
static bool isFunctionWord(POSTag pos)
```
判断是否为虚词（功能词）。

**返回**: 如果是虚词返回 `true`

**包含的词性**: `c`, `p`, `u`, `wp`

#### isProperNoun
```d
static bool isProperNoun(POSTag pos)
```
判断是否为专有名词。

**返回**: 如果是专有名词返回 `true`

**包含的词性**: `nh`, `ni`, `ns`, `nz`

## 💡 实用示例

### 示例 1: 统计句子中的词性分布

```d
import std.stdio;
import std.array;
import etc.ltp;
import etc.ltp.postags;

void main() {
    auto analyzer = new LTPAnalyzer("model");
    auto result = analyzer.analyze("美丽的北京是一座历史悠久的城市");
    
    // 统计各类词性数量
    int nounCount = 0, verbCount = 0, adjCount = 0;
    
    foreach (posTag; result.pos.pos) {
        auto pos = POSTagHelper.fromString(posTag);
        if (POSTagHelper.isNoun(pos)) nounCount++;
        if (POSTagHelper.isVerb(pos)) verbCount++;
        if (POSTagHelper.isAdjective(pos)) adjCount++;
    }
    
    writeln("名词: ", nounCount);
    writeln("动词: ", verbCount);
    writeln("形容词: ", adjCount);
}
```

### 示例 2: 提取专有名词（人名、地名、机构名）

```d
import std.stdio;
import etc.ltp;
import etc.ltp.postags;

void main() {
    auto analyzer = new LTPAnalyzer("model");
    auto result = analyzer.analyze("杜甫在北京大学教书");
    
    writeln("专有名词:");
    for (size_t i = 0; i < result.pos.words.length; i++) {
        auto pos = POSTagHelper.fromString(result.pos.pos[i]);
        if (POSTagHelper.isProperNoun(pos)) {
            string entityType;
            if (pos == POSTag.personName) entityType = "人名";
            else if (pos == POSTag.organizationName) entityType = "机构名";
            else if (pos == POSTag.geographicalName) entityType = "地名";
            else entityType = "其他专名";
            
            writeln(format("  %-8s (%s)", result.pos.words[i], entityType));
        }
    }
}
```

输出：
```
专有名词:
  杜甫       (人名)
  北京大学    (机构名)
```

### 示例 3: 过滤虚词

```d
import std.stdio;
import std.array;
import etc.ltp;
import etc.ltp.postags;

void main() {
    auto analyzer = new LTPAnalyzer("model");
    auto result = analyzer.analyze("我的书在你的桌子上");
    
    // 过滤掉虚词，保留实词
    string[] contentWords;
    for (size_t i = 0; i < result.pos.words.length; i++) {
        auto pos = POSTagHelper.fromString(result.pos.pos[i]);
        if (!POSTagHelper.isFunctionWord(pos)) {
            contentWords ~= result.pos.words[i];
        }
    }
    
    writeln("实词: ", contentWords);
    // 输出: 实词: ["我", "书", "你", "桌子"]
}
```

## 🎓 最佳实践

1. **使用枚举而非字符串**: 避免拼写错误，获得编译时检查
   ```d
   // ✅ 推荐
   if (pos == POSTag.geographicalName) { ... }
   
   // ❌ 不推荐
   if (posTag == "ns") { ... }
   ```

2. **使用辅助函数进行分类**: 代码更清晰
   ```d
   // ✅ 推荐
   if (POSTagHelper.isNoun(pos)) { ... }
   
   // ❌ 不推荐
   if (pos == POSTag.noun || pos == POSTag.personName || ...) { ... }
   ```

3. **缓存转换结果**: 避免重复转换
   ```d
   // ✅ 推荐
   auto posEnum = POSTagHelper.fromString(posTag);
   if (POSTagHelper.isNoun(posEnum)) { ... }
   if (POSTagHelper.isProperNoun(posEnum)) { ... }
   
   // ❌ 不推荐
   if (POSTagHelper.isNoun(POSTagHelper.fromString(posTag))) { ... }
   if (POSTagHelper.isProperNoun(POSTagHelper.fromString(posTag))) { ... }
   ```

## 📝 注意事项

1. **大小写敏感**: 标签字符串是小写的（"ns" 而非 "NS"）
2. **未知标签**: `fromString` 遇到未知标签会抛出异常（使用 `final switch`）
3. **依赖关系**: NER 需要 POS 结果，POS 需要 CWS 结果

## 🔗 相关资源

- [LTP 官方文档 - 附录](https://ltp.ai/docs/appendix.html)
- [863 词性标注集规范](https://ltp.ai/docs/appendix.html#id2)
- [LTPAnalyzer 优化说明](OPTIMIZATION.md)
