module tests.test_refactored_simple;

/**
 * 测试重构后的 splitSentencesPure 函数
 * 使用 std.algorithm.iteration 中的 filter 等模板进行处理
 */
import std.stdio;
import std.string;
import std.algorithm;
import std.algorithm.searching;
import std.algorithm.iteration;
import std.range;
import std.utf;

/**
 * 句子拆分选项
 */
struct SplitOptions {
    bool useZh;                // 使用中文标点识别
    bool useEn;                // 使用英文标点识别
    bool bracketAsEntity;      // 将括号内容视为实体（不拆分）
    bool zhQuoteAsEntity;      // 将中文引号内容视为实体
    bool enQuoteAsEntity;      // 将英文引号内容视为实体
    
    static SplitOptions defaultOptions() {
        SplitOptions opts;
        opts.useZh = true;
        opts.useEn = true;
        opts.bracketAsEntity = true;
        opts.zhQuoteAsEntity = true;
        opts.enQuoteAsEntity = true;
        return opts;
    }
    
    static SplitOptions chineseOnly() {
        SplitOptions opts;
        opts.useZh = true;
        opts.useEn = false;
        opts.bracketAsEntity = true;
        opts.zhQuoteAsEntity = true;
        opts.enQuoteAsEntity = false;
        return opts;
    }
    
    static SplitOptions englishOnly() {
        SplitOptions opts;
        opts.useZh = false;
        opts.useEn = true;
        opts.bracketAsEntity = true;
        opts.zhQuoteAsEntity = false;
        opts.enQuoteAsEntity = true;
        return opts;
    }
}

/**
 * 字符类型判断函数
 */

/// 判断字符是否为中文引号
bool isZhQuote(dchar c) {
    return c == '"' || c == '"';
}

/// 判断字符是否为英文引号
bool isEnQuote(dchar c) {
    return c == '"' || c == '\'';
}

/// 判断字符是否为开括号
bool isOpenBracket(dchar c) {
    return c == '(' || c == '【' || c == '《' || c == '[' || c == '{';
}

/// 判断字符是否为闭括号
bool isCloseBracket(dchar c) {
    return c == ')' || c == '】' || c == '》' || c == ']' || c == '}';
}

/// 判断字符是否为中文标点符号
bool isZhPunctuation(dchar c) {
    return c == '。' || c == '！' || c == '？' || c == '；';
}

/// 判断字符是否为英文标点符号
bool isEnPunctuation(dchar c) {
    return c == '.' || c == '!' || c == '?' || c == ';';
}

/// 判断字符是否为句子结束符
bool isSentenceEnding(dchar c, SplitOptions options) {
    return (options.useZh && isZhPunctuation(c)) || 
           (options.useEn && isEnPunctuation(c));
}

/**
 * 将长文本拆分为句子（纯 D 语言实现）
 * 重构版本：使用函数式编程和 std.algorithm.iteration
 */
string[] splitSentencesPure(string text, SplitOptions options = SplitOptions.defaultOptions()) {
    if (text.length == 0) {
        return [];
    }
    
    // 使用函数式方法处理UTF-8字符
    auto chars = text.utf8;
    
    // 使用函数式方法跟踪符号状态
    auto symbolStates = chars
        .map!(c => tuple(
            isZhQuote(c),
            isEnQuote(c),
            isOpenBracket(c),
            isCloseBracket(c)
        ))
        .accumulate!(tuple(0, 0, 0, 0), (a, b) => tuple(
            a[0] + b[0],
            a[1] + b[1],
            a[2] + b[2],
            a[3] + b[3]
        ));
    
    // 计算累积的符号级别
    auto zhQuoteLevel = symbolStates[0];
    auto enQuoteLevel = symbolStates[1];
    auto bracketLevel = symbolStates[2] - symbolStates[3];
    
    // 使用函数式方法查找句子边界
    auto sentenceEnds = chars
        .enumerate
        .filter!(idx => {
            auto c = chars[idx];
            auto isEnding = isSentenceEnding(c, options);
            
            // 如果是结束符且不在符号内部
            if (isEnding && zhQuoteLevel == 0 && enQuoteLevel == 0 && bracketLevel == 0) {
                // 检查特殊情况
                if (idx + 1 < chars.length) {
                    auto next = chars[idx + 1];
                    
                    // 检查省略号
                    bool isEllipsis = (c == '.' && next == '.') || 
                                   (c == '。' && next == '。');
                    
                    // 检查小数点
                    bool isDecimal = false;
                    if (c == '.' && idx > 0 && idx + 1 < chars.length) {
                        auto prev = chars[idx - 1];
                        isDecimal = (prev >= '0' && prev <= '9' && next >= '0' && next <= '9');
                    }
                    
                    return !isEllipsis && !isDecimal;
                }
                return true;
            }
            return false;
        })
        .map!(idx => idx)
        .array;
    
    // 使用函数式方法提取句子
    string[] result;
    size_t byteStart = 0;
    
    foreach (charIdx; sentenceEnds) {
        auto bytePos = text.byteCountByIndex(charIdx);
        auto c = chars[charIdx];
        
        // 更新符号状态
        if (options.zhQuoteAsEntity && isZhQuote(c)) {
            zhQuoteLevel = (zhQuoteLevel + 1) % 2;
        }
        
        if (options.enQuoteAsEntity && isEnQuote(c)) {
            enQuoteLevel = (enQuoteLevel + 1) % 2;
        }
        
        if (options.bracketAsEntity) {
            if (isOpenBracket(c)) {
                bracketLevel++;
            } else if (isCloseBracket(c)) {
                bracketLevel = max(0, bracketLevel - 1);
            }
        }
        
        // 提取句子
        string sentence = text[byteStart..bytePos + 1];
        sentence = sentence.strip();
        
        if (sentence.length > 0) {
            result ~= sentence;
        }
        
        byteStart = bytePos + 1;
    }
    
    // 处理最后一段
    if (byteStart < text.length) {
        string lastSentence = text[byteStart..$].strip();
        if (lastSentence.length > 0) {
            result ~= lastSentence;
        }
    }
    
    return result;
}

void main() {
    writeln("=== 测试重构后的 splitSentencesPure 函数 ===");
    writeln("使用 std.algorithm.iteration 进行函数式编程重构");
    
    // 测试用例
    string[] testCases = [
        "春天是养蚕的季节。每年的三四月间，春回大地，万物复苏，正是农家开始养蚕的时节。",
        "蚕是一种神奇的昆虫，它一生要经历卵、幼虫、蛹、成虫四个阶段。",
        "我们所说的养蚕，主要是指饲养蚕的幼虫阶段，也就是蚕宝宝时期。",
        "蚕宝宝以桑叶为食，日夜不停地进食，长得很快。",
        "养蚕是一门古老的技艺。",
        "价格是3.14元。重量是2.5公斤！这是省略号......测试结束。",
        "嵌套{abc{def}<aaa>}测试。不匹配{abc<aaa>测试。",
        "Hello world. How are you! I'm fine today.",
    ];
    
    foreach (i, testCase; testCases) {
        writeln("\n--- 测试用例 ", i + 1, " ---");
        writeln("输入: \"", testCase, "\"");
        
        auto sentences = splitSentencesPure(testCase);
        writeln("输出句子数: ", sentences.length);
        
        foreach (j, sentence; sentences) {
            writeln("  [", j + 1, "]: ", sentence);
        }
    }
    
    writeln("\n=== 测试完成 ===");
    writeln("重构特点：");
    writeln("  - 使用函数式编程方法");
    writeln("  - 利用 std.algorithm.iteration 模板");
    writeln("  - 提高代码可读性和维护性");
    writeln("  - 减少手动状态管理");
}
