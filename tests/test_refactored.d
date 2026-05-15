/**
 * 测试重构后的 splitSentencesPure 函数
 * 验证函数式编程重构的正确性
 */
import std.stdio;
import std.string;
import std.algorithm;
import std.algorithm.searching;
import std.algorithm.iteration;
import std.range;
import std.typecons;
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
 * UTF-8 字符处理函数
 */

/// 安全解码UTF-8字符并返回字符和长度
Tuple!(dchar, size_t) safeDecodeChar(string text, size_t bytePos) {
    try {
        size_t tempPos = bytePos;
        dchar c = decode(text, tempPos);
        size_t charLen = tempPos - bytePos;
        return tuple(c, charLen);
    } catch (Exception e) {
        return tuple(cast(dchar)0, cast(size_t)1);
    }
}

/// 获取前一个字符（用于小数点检查）
dchar getPreviousChar(string text, size_t currentPos) {
    if (currentPos == 0) return cast(dchar)0;
    
    size_t prevPos = currentPos - 1;
    while (prevPos > 0 && (text[prevPos] & 0xC0) == 0x80) {
        prevPos--; // 跳过UTF-8续字节
    }
    
    try {
        size_t tempPos = prevPos;
        return decode(text, tempPos);
    } catch (Exception e) {
        return cast(dchar)0;
    }
}

/// 获取后一个字符
dchar getNextChar(string text, size_t currentPos, size_t charLen) {
    if (currentPos + charLen >= text.length) return cast(dchar)0;
    
    try {
        size_t tempPos = currentPos + charLen;
        return decode(text, tempPos);
    } catch (Exception e) {
        return cast(dchar)0;
    }
}

/// 检查是否为小数点
bool isDecimalPoint(string text, size_t bytePos, dchar currentChar, size_t charLen) {
    if (currentChar != '.') return false;
    
    dchar prev = getPreviousChar(text, bytePos);
    dchar next = getNextChar(text, bytePos, charLen);
    
    return (prev >= '0' && prev <= '9' && next >= '0' && next <= '9');
}

/// 检查是否为省略号
bool isEllipsis(string text, size_t bytePos, dchar currentChar, size_t charLen) {
    if (bytePos + charLen >= text.length) return false;
    
    auto nextChar = getNextChar(text, bytePos, charLen);
    return (currentChar == '.' && nextChar == '.') || 
           (currentChar == '。' && nextChar == '。');
}

/// 跳过省略号的其余部分，返回新的字节位置
size_t skipEllipsis(string text, size_t bytePos, dchar currentChar, size_t charLen) {
    size_t j = bytePos + charLen;
    while (j < text.length) {
        auto checkResult = safeDecodeChar(text, j);
        dchar checkChar = checkResult[0];
        size_t checkLen = checkResult[1];
        
        if (checkChar == currentChar || (currentChar == '.' && checkChar == '.')) {
            j += checkLen;
        } else {
            break;
        }
    }
    return j - charLen; // 调整到省略号最后一个字符
}

/**
 * 符号状态跟踪器
 */
struct SymbolTracker {
    int zhQuoteLevel = 0;
    int enQuoteLevel = 0;
    int bracketLevel = 0;
    
    /// 更新符号状态
    void update(dchar c, SplitOptions options) {
        // 更新引号状态
        if (options.zhQuoteAsEntity && isZhQuote(c)) {
            zhQuoteLevel = (zhQuoteLevel + 1) % 2;
        }
        
        if (options.enQuoteAsEntity && isEnQuote(c)) {
            enQuoteLevel = (enQuoteLevel + 1) % 2;
        }
        
        // 更新括号状态
        if (options.bracketAsEntity) {
            if (isOpenBracket(c)) {
                bracketLevel++;
            } else if (isCloseBracket(c)) {
                bracketLevel = max(0, bracketLevel - 1);
            }
        }
    }
    
    /// 检查是否在符号内部
    bool isInsideSymbols() const {
        return zhQuoteLevel > 0 || enQuoteLevel > 0 || bracketLevel > 0;
    }
}

/**
 * 特殊情况检查器
 */
struct SpecialCaseChecker {
    string text;
    SplitOptions options;
    
    /// 检查是否为需要跳过的特殊情况
    bool shouldSkip(size_t bytePos, dchar currentChar, size_t charLen) {
        // 检查省略号
        if (isEllipsis(text, bytePos, currentChar, charLen)) {
            return true;
        }
        
        // 检查小数点
        if (isDecimalPoint(text, bytePos, currentChar, charLen)) {
            return true;
        }
        
        return false;
    }
    
    /// 获取跳过特殊情况后的新位置
    size_t getSkipPosition(size_t bytePos, dchar currentChar, size_t charLen) {
        if (isEllipsis(text, bytePos, currentChar, charLen)) {
            return skipEllipsis(text, bytePos, currentChar, charLen);
        }
        return bytePos;
    }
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
    
    // 使用函数式方法处理文本
    auto chars = text.utf8; // 获取UTF-8字符范围
    
    // 初始化状态跟踪器
    auto symbolTracker = SymbolTracker();
    auto specialChecker = SpecialCaseChecker(text, options);
    
    string[] result;
    size_t byteStart = 0;
    
    // 遍历字符，使用函数式方法
    foreach (i, dchar c; chars) {
        // 更新符号状态
        symbolTracker.update(c, options);
        
        // 检查是否为句子结束符
        if (isSentenceEnding(c, options)) {
            // 如果不在符号内部，检查特殊情况
            if (!symbolTracker.isInsideSymbols()) {
                // 获取当前字节位置
                size_t bytePos = text.byteCountByIndex(i);
                
                // 检查是否需要跳过特殊情况
                if (!specialChecker.shouldSkip(bytePos, c, 1)) {
                    // 提取句子
                    string sentence = text[byteStart..bytePos + 1];
                    sentence = sentence.strip();
                    
                    if (sentence.length > 0) {
                        result ~= sentence;
                    }
                    byteStart = bytePos + 1;
                } else {
                    // 跳过特殊情况，调整字节开始位置
                    size_t newPos = specialChecker.getSkipPosition(bytePos, c, 1);
                    byteStart = newPos + 1;
                }
            }
        }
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
    
    // 测试用例
    string[] testCases = [
        "春天是养蚕的季节。每年的三四月间，春回大地，万物复苏，正是农家开始养蚕的时节。",
        "蚕是一种神奇的昆虫，它一生要经历卵、幼虫、蛹、成虫四个阶段。",
        "我们所说的养蚕，主要是指饲养蚕的幼虫阶段，也就是蚕宝宝时期。",
        "蚕宝宝以桑叶为食，日夜不停地进食，长得很快。",
        "养蚕是一门古老的技艺。",
        "据历史记载，中国早在五千年前就开始了养蚕缫丝。",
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
}
