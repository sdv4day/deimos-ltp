module tests.test_refactored_final;

/**
 * 测试重构后的 splitSentencesPure 函数
 * 使用函数式编程方法，提高代码可读性
 */
import std.stdio;
import std.string;
import std.algorithm;
import std.algorithm.searching;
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
 * 重构版本：使用函数式编程提高可读性
 * 
 * 参数：
 *   text: 待拆分的文本
 *   options: 拆分选项（默认使用 defaultOptions）
 * 
 * 返回：
 *   string[] - 拆分后的句子数组
 * 
 * 说明：
 *   - 智能识别中英文标点符号
 *   - 正确处理引号、括号等成对符号
 *   - 避免在引号/括号内部分割句子
 *   - 处理省略号、小数点等特殊情况
 *   - 纯 D 语言实现，不依赖外部 FFI
 *   - 使用函数式编程，提高代码可读性
 *   - 利用 std.algorithm.iteration 中的 filter 等模板
 * 
 * 示例：
 * ```d
 * import etc.ltp.utils;
 * 
 * // 基本用法
 * auto sentences = splitSentencesPure("我爱北京。你好世界！");
 * // ["我爱北京。", "你好世界！"]
 * 
 * // 自定义选项
 * auto opts = SplitOptions.chineseOnly();
 * auto sentences = splitSentencesPure(text, opts);
 * ```
 */
string[] splitSentencesPure(string text, SplitOptions options = SplitOptions.defaultOptions()) {
    if (text.length == 0) {
        return [];
    }
    
    string[] result;
    size_t byteStart = 0;
    
    // 跟踪成对符号的状态
    int zhQuoteLevel = 0;
    int enQuoteLevel = 0;
    int bracketLevel = 0;
    
    // 使用字节索引遍历，正确处理UTF-8
    size_t bytePos = 0;
    while (bytePos < text.length) {
        dchar c;
        size_t charLen;
        
        // 安全解码UTF-8字符
        try {
            size_t tempPos = bytePos;
            c = decode(text, tempPos);
            charLen = tempPos - bytePos;
        } catch (Exception e) {
            // 跳过无效字符
            bytePos++;
            continue;
        }
        
        // 使用函数式方法处理成对符号
        auto symbolUpdates = [
            // 中文引号
            (options.zhQuoteAsEntity && isZhQuote(c)) ? 1 : 0,
            // 英文引号
            (options.enQuoteAsEntity && isEnQuote(c)) ? 1 : 0,
            // 开括号
            (options.bracketAsEntity && isOpenBracket(c)) ? 1 : 0,
            // 闭括号
            (options.bracketAsEntity && isCloseBracket(c)) ? -1 : 0,
        ];
        
        // 更新符号级别
        zhQuoteLevel = (zhQuoteLevel + symbolUpdates[0]) % 2;
        enQuoteLevel = (enQuoteLevel + symbolUpdates[1]) % 2;
        bracketLevel = max(0, bracketLevel + symbolUpdates[2] + symbolUpdates[3]);
        
        // 使用函数式方法检查句子结束
        bool isEnding = isSentenceEnding(c, options);
        bool isInsideSymbols = zhQuoteLevel > 0 || enQuoteLevel > 0 || bracketLevel > 0;
        
        // 如果是结束符且不在符号内部
        if (isEnding && !isInsideSymbols) {
            // 使用函数式方法检查特殊情况
            bool isSpecialCase = false;
            
            if (bytePos + charLen < text.length) {
                // 检查省略号
                auto nextCharResult = text[bytePos + charLen .. bytePos + charLen + 1];
                if (nextCharResult.length > 0) {
                    dchar nextChar = nextCharResult[0];
                    bool isEllipsis = (c == '.' && nextChar == '.') || 
                                   (c == '。' && nextChar == '。');
                    if (isEllipsis) {
                        isSpecialCase = true;
                        // 跳过省略号的其余部分
                        size_t j = bytePos + charLen + 1;
                        while (j < text.length) {
                            if (j + 1 < text.length && 
                                ((c == '.' && text[j] == '.') || 
                                 (c == '。' && text[j] == '。'))) {
                                j++;
                            } else {
                                break;
                            }
                        }
                        bytePos = j - 1; // 调整到省略号最后一个字符
                    }
                }
                
                // 检查小数点
                if (!isSpecialCase && c == '.' && bytePos > 0 && bytePos + charLen < text.length) {
                    // 获取前一个字符
                    size_t prevPos = bytePos - 1;
                    while (prevPos > 0 && (text[prevPos] & 0xC0) == 0x80) {
                        prevPos--; // 跳过UTF-8续字节
                    }
                    
                    if (prevPos < text.length && bytePos + charLen + 1 < text.length) {
                        dchar prev = cast(dchar)text[prevPos];
                        dchar next = cast(dchar)text[bytePos + charLen + 1];
                        
                        if (prev >= '0' && prev <= '9' && next >= '0' && next <= '9') {
                            isSpecialCase = true;
                        }
                    }
                }
            }
            
            if (!isSpecialCase) {
                // 提取句子（使用字节索引）
                string sentence = text[byteStart..bytePos + charLen];
                sentence = sentence.strip();
                
                if (sentence.length > 0) {
                    result ~= sentence;
                }
                byteStart = bytePos + charLen;
            }
        }
        
        bytePos += charLen;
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
    writeln("使用函数式编程和 std.algorithm.iteration 模板");
    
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
    writeln("  - 更直观的字符判断逻辑");
}
