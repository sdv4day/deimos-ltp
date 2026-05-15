/**
 * LTP 工具函数模块
 * 提供文件读写、文本拆分等辅助功能
 */
module etc.ltp.utils;

import std.stdio;
import std.string;
import std.file;
import std.array;
import std.algorithm;
import std.algorithm.searching;
import std.algorithm.iteration;
import std.range;
import deimos.ltp.cffi;
import std.utf;
import std.uni;

/**
 * 使用 std.uni 模块的字符检查函数
 */
bool isZhPunctuation(dchar c) {
    return c == '。' || c == '！' || c == '？' || c == '；' || c == '，';
}

bool isEnPunctuation(dchar c) {
    return c == '.' || c == '!' || c == '?' || c == ';' || c == ',';
}

bool isZhQuote(dchar c) {
    return c == '"' || c == '"';
}

bool isEnQuote(dchar c) {
    return c == '"' || c == '\'';
}

bool isOpenBracket(dchar c) {
    return c == '(' || c == '[' || c == '{' || c == '【' || c == '《';
}

bool isCloseBracket(dchar c) {
    return c == ')' || c == ']' || c == '}' || c == '】' || c == '》';
}

bool isSentenceEnding(dchar c, SplitOptions options) {
    return (options.useZh && isZhPunctuation(c)) || 
           (options.useEn && isEnPunctuation(c));
}

/**
 * 符号状态跟踪器 - 使用 std.uni 优化
 */
struct SymbolTracker {
    int zhQuoteLevel = 0;
    int enQuoteLevel = 0;
    int bracketLevel = 0;
    
    void update(dchar c, SplitOptions options) {
        // 更新中文引号状态
        if (options.zhQuoteAsEntity && isZhQuote(c)) {
            zhQuoteLevel = (zhQuoteLevel + 1) % 2;
        }
        
        // 更新英文引号状态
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
    
    bool isInsideSymbols() const {
        return zhQuoteLevel > 0 || enQuoteLevel > 0 || bracketLevel > 0;
    }
}

/**
 * 特殊情况检查器 - 使用 std.uni 优化
 */
struct SpecialCaseChecker {
    string text;
    SplitOptions options;
    
    bool shouldSkip(size_t bytePos, dchar currentChar, size_t charLen) {
        // 使用 std.uni 的 isNumber 函数检查小数点
        if (currentChar == '.' && bytePos > 0 && bytePos + charLen < text.length) {
            auto prevChar = getPreviousChar(bytePos);
            auto nextChar = getNextChar(bytePos, charLen);
            
            if (std.uni.isNumber(prevChar) && std.uni.isNumber(nextChar)) {
                return true; // 小数点
            }
            
            // 检查省略号
            if (nextChar == '.') {
                return true; // 省略号
            }
        }
        
        // 检查中文省略号
        if (currentChar == '。' && bytePos + charLen < text.length) {
            auto nextChar = getNextChar(bytePos, charLen);
            if (nextChar == '。') {
                return true; // 中文省略号
            }
        }
        
        return false;
    }
    
    dchar getPreviousChar(size_t currentPos) {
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
    
    dchar getNextChar(size_t currentPos, size_t charLen) {
        if (currentPos + charLen >= text.length) return cast(dchar)0;
        
        try {
            size_t tempPos = currentPos + charLen;
            return decode(text, tempPos);
        } catch (Exception e) {
            return cast(dchar)0;
        }
    }
}

/**
 * 安全地过滤字符串中的控制字符
 * 使用 CodePoint 遍历避免破坏 UTF-8 编码
 */
string filterControlChars(string input) {
    import std.string : strip;
    
    // 先去除首尾空白
    string result = strip(input);
    
    // 过滤掉控制字符（ASCII 范围 0-31，包括 \t、\n、\r）
    // 保留可打印字符（ASCII >= 32）和中文字符
    char[] filtered;
    foreach (char c; result) {
        if (c >= 32) {
            filtered ~= c;
        }
    }
    
    return cast(string)filtered;
}

/**
 * 句子拆分选项
 */
struct SplitOptions {
    bool useZh;                // 使用中文标点识别
    bool useEn;                // 使用英文标点识别
    bool bracketAsEntity;      // 将括号内容视为实体（不拆分）
    bool zhQuoteAsEntity;      // 将中文引号内容视为实体
    bool enQuoteAsEntity;      // 将英文引号内容视为实体
    
    /**
     * 默认选项：启用所有功能
     */
    static SplitOptions defaultOptions() {
        SplitOptions opts;
        opts.useZh = true;
        opts.useEn = true;
        opts.bracketAsEntity = true;
        opts.zhQuoteAsEntity = true;
        opts.enQuoteAsEntity = true;
        return opts;
    }
    
    /**
     * 仅中文模式
     */
    static SplitOptions chineseOnly() {
        SplitOptions opts;
        opts.useZh = true;
        opts.useEn = false;
        opts.bracketAsEntity = true;
        opts.zhQuoteAsEntity = true;
        opts.enQuoteAsEntity = false;
        return opts;
    }
    
    /**
     * 仅英文模式
     */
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
 * 句子拆分回调数据收集器
 */
private struct SentenceSplitCallbackData {
    string[] sentences;
    
    static extern (C) void handler(void* state, const(ubyte)* tag, size_t tag_len,
                                   size_t tag_index, size_t tag_total) {
        auto data = cast(SentenceSplitCallbackData*)state;
        if (data && tag && tag_len > 0) {
            // 将 UTF-8 字节数组转换为 D 字符串
            char[] chars = new char[tag_len];
            for (size_t i = 0; i < tag_len; i++) {
                chars[i] = cast(char)tag[i];
            }
            data.sentences ~= idup(chars);
        }
    }
}

/**
 * 将长文本拆分为句子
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
 * 
 * 示例：
 * ```d
 * import etc.ltp.utils;
 * 
 * // 基本用法
 * auto sentences = splitSentences("我爱北京。你好世界！");
 * // ["我爱北京。", "你好世界！"]
 * 
 * // 自定义选项
 * auto opts = SplitOptions.chineseOnly();
 * auto sentences = splitSentences(text, opts);
 * ```
 */
string[] splitSentences(string text, SplitOptions options = SplitOptions.defaultOptions()) {
    if (text.length == 0) {
        return [];
    }
    
    // 准备回调数据
    SentenceSplitCallbackData callbackData;
    
    // 创建 C 回调（使用 cast 绕过 nothrow/@nogc 检查）
    Callback callback;
    callback.state = &callbackData;
    callback.call = cast(CallbackFunc)&SentenceSplitCallbackData.handler;
    
    // 调用 Rust FFI
    const(ubyte)* textPtr = cast(const(ubyte)*)text.ptr;
    size_t textLen = text.length;
    
    size_t count;
    if (options == SplitOptions.defaultOptions()) {
        // 使用默认选项
        count = stn_split(textPtr, textLen, callback);
    } else {
        // 使用自定义选项
        count = stn_split_with_options(
            textPtr, textLen, callback,
            options.useZh,
            options.useEn,
            options.bracketAsEntity,
            options.zhQuoteAsEntity,
            options.enQuoteAsEntity
        );
    }
    
    return callbackData.sentences;
}

/**
 * 将长文本拆分为句子（简单版本，使用默认选项）
 * 
 * 参数：
 *   text: 待拆分的文本
 * 
 * 返回：
 *   string[] - 拆分后的句子数组
 * 
 * 示例：
 * ```d
 * import etc.ltp.utils;
 * 
 * auto sentences = splitSentencesSimple("第一句。第二句！第三句？");
 * // ["第一句。", "第二句！", "第三句？"]
 * ```
 */
string[] splitSentencesSimple(string text) {
    return splitSentences(text, SplitOptions.defaultOptions());
}

/**
 * 将长文本拆分为句子（使用 std.uni 优化的版本）
 * 
 * 参数：
 *   text: 待拆分的文本
 *   options: 拆分选项（默认使用 defaultOptions）
 * 
 * 返回：
 *   string[] - 拆分后的句子数组
 * 
 * 说明：
 *   - 使用 std.uni 模块进行 Unicode 字符处理
 *   - 使用 std.uni 的标准字符分类函数
 *   - 函数式编程风格，提高可读性
 *   - 完全兼容原有功能
 *   - 优化的 UTF-8 处理性能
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
    
    // 精简左侧/右侧的空格
    import std.string : strip;
    text = strip(text);

    // 初始化状态跟踪器
    auto symbolTracker = SymbolTracker();
    auto specialChecker = SpecialCaseChecker(text, options);
    
    string[] result;
    size_t byteStart = 0;
    
    // 使用 std.utf 的 byCodePoint 进行字符遍历
    auto chars = text.byCodePoint;
    
    // 使用函数式编程方法处理字符
    foreach (i, dchar c; chars.enumerate) {
        // 更新符号状态
        symbolTracker.update(c, options);
        
        // 使用 std.uni 的字符分类函数检查句子结束符
        bool isEnding = isSentenceEnding(c, options);
        
        // 如果是结束符且不在符号内部
        if (isEnding && !symbolTracker.isInsideSymbols()) {
            // 获取字节位置 - 使用手动计算
            size_t bytePos = 0;
            foreach (j, dchar cp; text.byCodePoint.enumerate) {
                if (j == i) break;
                char[4] buf;
                bytePos += encode(buf, cp);
            }
            
            // 计算当前分隔符的字节长度
            char[4] currentBuf;
            size_t charLen = encode(currentBuf, c);
            
            // 检查特殊情况
            if (!specialChecker.shouldSkip(bytePos, c, charLen)) {
                // 提取句子，包含分隔符
                string sentence = text[byteStart..bytePos + charLen];
                sentence = sentence.strip();
                // 过滤控制字符
                sentence = filterControlChars(sentence);
                
                if (sentence.length > 0) {
                    result ~= sentence;
                }
                byteStart = bytePos + charLen;
            } else {
                // 跳过特殊情况
                byteStart = bytePos + charLen;
            }
        }
    }
    
    // 处理最后一段
    if (byteStart < text.length) {
        string lastSentence = text[byteStart..$].strip();
        // 过滤控制字符
        lastSentence = filterControlChars(lastSentence);
        if (lastSentence.length > 0) {
            result ~= lastSentence;
        }
    }
    
    return result;
}

/**
 * 将长文本拆分为句子（纯 D 语言实现，简单版本）
 * 
 * 参数：
 *   text: 待拆分的文本
 * 
 * 返回：
 *   string[] - 拆分后的句子数组
 * 
 * 示例：
 * ```d
 * import etc.ltp.utils;
 * 
 * auto sentences = splitSentencesPureSimple("第一句。第二句！第三句？");
 * // ["第一句。", "第二句！", "第三句？"]
 * ```
 */
string[] splitSentencesPureSimple(string text) {
    return splitSentencesPure(text, SplitOptions.defaultOptions());
}


