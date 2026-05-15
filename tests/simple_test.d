module simple_test;

import std.stdio;
import std.string;
import std.algorithm;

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
}

/**
 * 将长文本拆分为句子（纯 D 语言实现）
 */
string[] splitSentencesPure(string text, SplitOptions options = SplitOptions.defaultOptions()) {
    if (text.length == 0) {
        return [];
    }
    
    string[] result;
    size_t start = 0;
    
    foreach (i, dchar c; text) {
        // 检查是否为句子结束符
        bool isEnding = false;
        if (options.useZh && (c == '。' || c == '！' || c == '？' || c == '；')) {
            isEnding = true;
        } else if (options.useEn && (c == '.' || c == '!' || c == '?' || c == ';')) {
            isEnding = true;
        }
        
        // 如果是结束符，提取句子
        if (isEnding) {
            string sentence = text[start..i+1];
            sentence = sentence.strip();
            
            if (sentence.length > 0) {
                result ~= sentence;
            }
            start = i + 1;
        }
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
    writeln("=== 简单测试 splitSentencesPure ===");
    
    // 测试 1: 英文句子
    writeln("\n--- 测试英文句子 ---");
    string text1 = "Hello world. How are you! I'm fine?";
    auto sentences1 = splitSentencesPure(text1);
    
    writeln("输入: ", text1);
    writeln("输出: ");
    foreach (i, sentence; sentences1) {
        writeln("  [", i, "]: ", sentence);
    }
    
    // 测试 2: 中文句子（使用 ASCII）
    writeln("\n--- 测试中文句子（ASCII） ---");
    string text2 = "我喜欢编程。你好世界！今天很好？";
    auto sentences2 = splitSentencesPure(text2);
    
    writeln("输入: ", text2);
    writeln("输出: ");
    foreach (i, sentence; sentences2) {
        writeln("  [", i, "]: ", sentence);
    }
    
    writeln("\n=== 测试完成 ===");
}
