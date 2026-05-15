/**
 * 简化的测试语料验证程序
 * 专注于核心功能测试，避免 UTF-8 编码问题
 */
import std.stdio;
import std.string;
import std.algorithm;
import std.file;
import std.datetime;
import std.format;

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
 * 将长文本拆分为句子（纯 D 语言实现）
 * 改进版本，更好地处理 UTF-8 编码
 */
string[] splitSentencesPure(string text, SplitOptions options = SplitOptions.defaultOptions()) {
    if (text.length == 0) {
        return [];
    }
    
    string[] result;
    size_t start = 0;
    
    // 跟踪成对符号的状态
    int zhQuoteLevel = 0;
    int enQuoteLevel = 0;
    int bracketLevel = 0;
    
    // 使用索引遍历而不是 foreach，避免 UTF-8 问题
    for (size_t i = 0; i < text.length; ) {
        dchar c;
        size_t charLen = 1;
        
        // 安全获取字符
        try {
            c = text[i];
            // 处理多字节 UTF-8 字符
            if (c >= 0x80) {
                // 简单处理：跳过可能的多字节字符
                while (i + charLen < text.length && cast(ubyte)text[i + charLen] >= 0x80 && charLen < 4) {
                    charLen++;
                }
            }
        } catch (Exception e) {
            // 跳过无效字符
            i++;
            continue;
        }
        
        // 处理成对符号
        if (options.zhQuoteAsEntity) {
            if (c == '"' || c == '"') {
                zhQuoteLevel = (zhQuoteLevel + 1) % 2;
            }
        }
        
        if (options.enQuoteAsEntity) {
            if (c == '"' || c == '\'') {
                enQuoteLevel = (enQuoteLevel + 1) % 2;
            }
        }
        
        if (options.bracketAsEntity) {
            if (c == '(' || c == '【' || c == '《' || c == '[' || c == '{') {
                bracketLevel++;
            } else if (c == ')' || c == '】' || c == '》' || c == ']' || c == '}') {
                bracketLevel = max(0, bracketLevel - 1);
            }
        }
        
        // 检查是否为句子结束符
        bool isEnding = false;
        if (options.useZh && (c == '。' || c == '！' || c == '？' || c == '；')) {
            isEnding = true;
        } else if (options.useEn && (c == '.' || c == '!' || c == '?' || c == ';')) {
            isEnding = true;
        }
        
        // 如果是结束符且不在成对符号内部
        if (isEnding && zhQuoteLevel == 0 && enQuoteLevel == 0 && bracketLevel == 0) {
            // 检查是否为省略号或特殊情况
            bool isSpecialCase = false;
            
            // 检查省略号（中文……或英文...）
            if (i + charLen < text.length) {
                dchar next = text[i + charLen];
                if ((c == '.' && next == '.') || (c == '。' && next == '。')) {
                    isSpecialCase = true;
                    // 跳过省略号的其余部分
                    size_t j = i + charLen;
                    while (j < text.length && (text[j] == c || (c == '.' && text[j] == '.'))) {
                        j++;
                    }
                    i = j - 1; // 调整循环索引
                }
            }
            
            // 检查小数点（数字.数字）
            if (c == '.' && i > 0 && i + charLen < text.length) {
                dchar prev = text[i - 1];
                dchar next = text[i + charLen];
                if (prev >= '0' && prev <= '9' && next >= '0' && next <= '9') {
                    isSpecialCase = true;
                }
            }
            
            if (!isSpecialCase) {
                // 提取句子（从 start 到当前位置 i+1）
                string sentence = text[start..i+charLen];
                sentence = sentence.strip(); // 去除首尾空白
                
                if (sentence.length > 0) {
                    result ~= sentence;
                }
                start = i + charLen;
            }
        }
        
        i += charLen;
    }
    
    // 处理最后一段
    if (start < text.length) {
        string lastSentence = text[start..$].strip();
        if (lastSentence.length > 0) {
            result ~= lastSentence;
        }
    }
    
    return result;
}

void main() {
    writeln("=== 简化测试语料验证 splitSentencesPure 函数 ===");
    
    // 创建简单的测试文本
    string[] testTexts = [
        "春天是养蚕的季节。每年的三四月间，春回大地，万物复苏，正是农家开始养蚕的时节。",
        "蚕是一种神奇的昆虫，它一生要经历卵、幼虫、蛹、成虫四个阶段。我们所说的养蚕，主要是指饲养蚕的幼虫阶段，也就是蚕宝宝时期。",
        "蚕宝宝以桑叶为食，日夜不停地进食，长得很快！养蚕是一门古老的技艺。",
        "Hello world. How are you! I'm fine today.",
        "价格是3.14元。重量是2.5公斤！这是省略号......测试结束。"
    ];
    
    foreach (i, testText; testTexts) {
        writeln("\n--- 测试文本 ", i + 1, " ---");
        writeln("输入: ", testText);
        
        auto sentences = splitSentencesPure(testText);
        writeln("输出句子数: ", sentences.length);
        
        foreach (j, sentence; sentences) {
            writeln("  [", j, "]: ", sentence);
        }
    }
    
    // 测试不同配置
    writeln("\n--- 测试不同配置选项 ---");
    string mixedText = "中文句子。English sentence! 中文句子？";
    
    writeln("测试文本: ", mixedText);
    
    // 默认配置
    auto defaultOpts = SplitOptions.defaultOptions();
    auto defaultResult = splitSentencesPure(mixedText, defaultOpts);
    writeln("默认配置句子数: ", defaultResult.length);
    
    // 仅中文模式
    auto zhOnly = SplitOptions.chineseOnly();
    auto zhResult = splitSentencesPure(mixedText, zhOnly);
    writeln("仅中文模式句子数: ", zhResult.length);
    
    // 仅英文模式
    auto enOnly = SplitOptions.englishOnly();
    auto enResult = splitSentencesPure(mixedText, enOnly);
    writeln("仅英文模式句子数: ", enResult.length);
    
    writeln("\n=== 测试完成 ===");
}
