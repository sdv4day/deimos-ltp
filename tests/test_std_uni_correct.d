/**
 * 使用 std.uni 模块的正确验证
 * 基于 std.uni 模块单元测试的正确使用方法
 */
module tests.test_std_uni_correct;

import std.stdio;
import std.uni;

void main() {
    writeln("=== std.uni 模块正确使用验证 ===");
    
    // 1. 验证 unicode() 函数创建 CodepointSet - 使用字符串参数
    writeln("\n--- 1. CodepointSet 创建 ---");
    auto zhQuotes = unicode('"') | unicode('"');
    writeln("中文引号集: ", zhQuotes.length, " 个字符");
    
    auto enQuotes = unicode('"') | unicode('\'');
    writeln("英文引号集: ", enQuotes.length, " 个字符");
    
    auto brackets = unicode('(') | unicode(')');
    writeln("简单括号集: ", brackets.length, " 个字符");
    
    auto zhPunct = unicode('。') | unicode('！') | unicode('？') | unicode('；');
    writeln("中文标点集: ", zhPunct.length, " 个字符");
    
    auto enPunct = unicode('.') | unicode('!') | unicode('?') | unicode(';');
    writeln("英文标点集: ", enPunct.length, " 个字符");
    
    // 2. 验证字符查找功能
    writeln("\n--- 2. 字符查找功能 ---");
    dchar testChar = '。';
    writeln("测试字符 '。':");
    writeln("  在中文标点集中: ", zhPunct.canFind(testChar));
    writeln("  在英文标点集中: ", enPunct.canFind(testChar));
    writeln("  在中文引号集中: ", zhQuotes.canFind(testChar));
    writeln("  在英文引号集中: ", enQuotes.canFind(testChar));
    writeln("  在括号集中: ", brackets.canFind(testChar));
    
    // 3. 验证字符分类函数
    writeln("\n--- 3. 字符分类函数 ---");
    writeln("isAlpha('A'): ", std.uni.isAlpha('A'));
    writeln("isAlpha('中'): ", std.uni.isAlpha('中'));
    writeln("isNumber('3'): ", std.uni.isNumber('3'));
    writeln("isNumber('A'): ", std.uni.isNumber('A'));
    writeln("isPunctuation('。'): ", std.uni.isPunctuation('。'));
    writeln("isPunctuation('.'): ", std.uni.isPunctuation('.'));
    writeln("isWhite(' '): ", std.uni.isWhite(' '));
    writeln("isWhite('\\t'): ", std.uni.isWhite('\t'));
    writeln("isWhite('\\n'): ", std.uni.isWhite('\n'));
    
    // 4. 验证规范化功能
    writeln("\n--- 4. 规范化功能 ---");
    string testText = "Äffin"; // A + ̈ + f + f + i + n
    writeln("原始文本: ", testText);
    
    auto nfc = normalize!NFC(testText);
    writeln("NFC 规范化: ", nfc);
    
    auto nfd = normalize!NFD(testText);
    writeln("NFD 规范化: ", nfd);
    
    // 5. 验证 Grapheme 处理
    writeln("\n--- 5. Grapheme 处理 ---");
    string graphemeText = "A" ~ "\u0308" ~ "ffin"; // A + ̈ + ff + in
    writeln("Grapheme 文本: ", graphemeText);
    
    auto graphemes = graphemeText.byGrapheme;
    writeln("Grapheme 数量: ", graphemes.length);
    foreach (i, g; graphemes.enumerate) {
        writeln("  Grapheme ", i + 1, ": ", g);
    }
    
    // 6. 验证 CodepointSet 的高级用法
    writeln("\n--- 6. CodepointSet 高级用法 ---");
    
    // 创建自定义字符集
    auto customSet = unicode("abc") | unicode("123");
    writeln("自定义字符集: ", customSet.length, " 个字符");
    
    // 测试包含关系
    writeln("'a' 在自定义集中: ", customSet.canFind('a'));
    writeln("'1' 在自定义集中: ", customSet.canFind('1'));
    writeln("'x' 在自定义集中: ", customSet.canFind('x'));
    
    // 7. 验证 Unicode 属性
    writeln("\n--- 7. Unicode 属性测试 ---");
    writeln("isLower('a'): ", std.uni.isLower('a'));
    writeln("isUpper('A'): ", std.uni.isUpper('A'));
    writeln("isSpace(' '): ", std.uni.isSpace(' '));
    writeln("isControl('\\n'): ", std.uni.isControl('\n'));
    
    // 8. 验证字符串处理
    writeln("\n--- 8. 字符串处理 ---");
    string testString = "Hello 世界！";
    writeln("测试字符串: ", testString);
    
    // 使用 byCodePoint 遍历
    writeln("CodePoint 遍历:");
    foreach (i, cp; testString.byCodePoint) {
        writeln("  [", i, "]: ", cp, " (U+", format("%04X", cast(uint)cp), ")");
    }
    
    // 使用 byGrapheme 遍历
    writeln("Grapheme 遍历:");
    foreach (i, g; testString.byGrapheme) {
        writeln("  [", i, "]: ", g);
    }
    
    writeln("\n=== 验证完成 ===");
    writeln("std.uni 模块提供了丰富的 Unicode 处理功能：");
    writeln("  - CodepointSet: 高效的字符集操作");
    writeln("  - 字符分类: isAlpha, isNumber, isPunctuation 等");
    writeln("  - 规范化: normalize 函数支持 NFC, NFD, NFKC, NFKD");
    writeln("  - Grapheme: byGrapheme, decodeGrapheme 等");
    writeln("  - 性能优化: 内部使用 Trie 数据结构");
    writeln("  - UTF-8 安全: 与 std.utf 模块配合使用");
}
