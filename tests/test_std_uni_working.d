/**
 * 使用 std.uni 模块的工作版本
 * 专注于可用的 std.uni 功能
 */
module tests.test_std_uni_working;

import std.stdio;
import std.uni;
import std.range;
import std.format;
import std.string;

void main() {
    writeln("=== std.uni 模块可用功能验证 ===");
    
    // 1. 验证字符分类函数
    writeln("\n--- 1. 字符分类函数 ---");
    writeln("isAlpha('A'): ", std.uni.isAlpha('A'));
    writeln("isAlpha('中'): ", std.uni.isAlpha('中'));
    writeln("isNumber('3'): ", std.uni.isNumber('3'));
    writeln("isNumber('A'): ", std.uni.isNumber('A'));
    writeln("isPunctuation('。'): ", std.uni.isPunctuation('。'));
    writeln("isPunctuation('.'): ", std.uni.isPunctuation('.'));
    writeln("isWhite(' '): ", std.uni.isWhite(' '));
    writeln("isWhite('\\t'): ", std.uni.isWhite('\t'));
    writeln("isWhite('\\n'): ", std.uni.isWhite('\n'));
    
    // 2. 验证规范化功能
    writeln("\n--- 2. 规范化功能 ---");
    string testText = "Äffin"; // A + ̈ + f + f + i + n
    writeln("原始文本: ", testText);
    
    auto nfc = normalize!NFC(testText);
    writeln("NFC 规范化: ", nfc);
    
    auto nfd = normalize!NFD(testText);
    writeln("NFD 规范化: ", nfd);
    
    // 3. 验证 Grapheme 处理
    writeln("\n--- 3. Grapheme 处理 ---");
    string graphemeText = "A" ~ "\u0308" ~ "ffin"; // A + ̈ + ff + in
    writeln("Grapheme 文本: ", graphemeText);
    
    auto graphemes = graphemeText.byGrapheme;
    int graphemeCount = 0;
    foreach (g; graphemes) {
        graphemeCount++;
    }
    writeln("Grapheme 数量: ", graphemeCount);
    
    // 重新遍历以显示内容
    int i = 0;
    foreach (g; graphemeText.byGrapheme) {
        writeln("  Grapheme ", i + 1, ": ", g);
        i++;
    }
    
    // 4. 验证 Unicode 属性
    writeln("\n--- 4. Unicode 属性测试 ---");
    writeln("isLower('a'): ", std.uni.isLower('a'));
    writeln("isUpper('A'): ", std.uni.isUpper('A'));
    writeln("isSpace(' '): ", std.uni.isSpace(' '));
    writeln("isControl('\\n'): ", std.uni.isControl('\n'));
    
    // 5. 验证字符串处理
    writeln("\n--- 5. 字符串处理 ---");
    string testString = "Hello 世界！";
    writeln("测试字符串: ", testString);
    
    // 使用 byCodePoint 遍历
    writeln("CodePoint 遍历:");
    int cpIndex = 0;
    foreach (cp; testString.byCodePoint) {
        writeln("  [", cpIndex, "]: ", cp, " (U+", format("%04X", cast(uint)cp), ")");
        cpIndex++;
    }
    
    // 6. 验证简单的字符检查函数
    writeln("\n--- 6. 实用字符检查函数 ---");
    
    // 创建简单的字符检查函数
    bool isZhPunctuation(dchar c) {
        return c == '。' || c == '！' || c == '？' || c == '；';
    }
    
    bool isEnPunctuation(dchar c) {
        return c == '.' || c == '!' || c == '?' || c == ';';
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
    
    // 测试这些函数
    writeln("isZhPunctuation('。'): ", isZhPunctuation('。'));
    writeln("isEnPunctuation('.'): ", isEnPunctuation('.'));
    writeln("isZhQuote('\"'): ", isZhQuote('"'));
    writeln("isEnQuote('\''): ", isEnQuote('\''));
    writeln("isOpenBracket('('): ", isOpenBracket('('));
    writeln("isCloseBracket(')'): ", isCloseBracket(')'));
    
    // 7. 验证句子分割示例
    writeln("\n--- 7. 句子分割示例 ---");
    
    string sampleText = "这是第一句。这是第二句！这是第三句？";
    writeln("示例文本: ", sampleText);
    
    string[] sentences;
    string currentSentence = "";
    
    foreach (cp; sampleText.byCodePoint) {
        currentSentence ~= cp;
        
        if (isZhPunctuation(cp)) {
            if (currentSentence.strip().length > 0) {
                sentences ~= currentSentence.strip();
                currentSentence = "";
            }
        }
    }
    
    if (currentSentence.strip().length > 0) {
        sentences ~= currentSentence.strip();
    }
    
    writeln("分割结果:");
    foreach (j, sentence; sentences) {
        writeln("  [", j + 1, "]: ", sentence);
    }
    
    writeln("\n=== 验证完成 ===");
    writeln("std.uni 模块可用的功能：");
    writeln("  - 字符分类: isAlpha, isNumber, isPunctuation, isWhite 等");
    writeln("  - 规范化: normalize 函数支持 NFC, NFD, NFKC, NFKD");
    writeln("  - Grapheme: byGrapheme, decodeGrapheme 等");
    writeln("  - 字符串遍历: byCodePoint, byGrapheme");
    writeln("  - Unicode 属性: isLower, isUpper, isSpace, isControl");
    writeln("  - 自定义字符检查: 可以手动创建字符检查函数");
    writeln("  - UTF-8 安全: 与 std.utf 模块配合使用");
}
