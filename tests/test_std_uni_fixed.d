/**
 * 使用 std.uni 模块的修正版本
 * 基于 std.uni 模块的正确使用方法
 */
module tests.test_std_uni_fixed;

import std.stdio;
import std.uni;
import std.range;
import std.format;

void main() {
    writeln("=== std.uni 模块正确使用验证 ===");
    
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
    
    // 6. 验证 CodepointSet 的正确使用
    writeln("\n--- 6. CodepointSet 正确使用 ---");
    
    // 使用预定义的 Unicode 属性集合
    auto letters = unicode!Unicode.Letter; // 使用 Unicode 属性
    writeln("字母集合大小: ", letters.length);
    
    // 测试字符是否在集合中
    writeln("'A' 是字母: ", letters.contains('A'));
    writeln("'中' 是字母: ", letters.contains('中'));
    writeln("'3' 是字母: ", letters.contains('3'));
    
    // 7. 验证标点符号集合
    writeln("\n--- 7. 标点符号集合 ---");
    auto punctuation = unicode!Unicode.Punctuation;
    writeln("标点符号集合大小: ", punctuation.length);
    
    writeln("'。' 是标点: ", punctuation.contains('。'));
    writeln("'.', 是标点: ", punctuation.contains('.'));
    writeln("'A' 是标点: ", punctuation.contains('A'));
    
    // 8. 验证数字集合
    writeln("\n--- 8. 数字集合 ---");
    auto numbers = unicode!Unicode.Number;
    writeln("数字集合大小: ", numbers.length);
    
    writeln("'3' 是数字: ", numbers.contains('3'));
    writeln("'A' 是数字: ", numbers.contains('A'));
    
    // 9. 验证自定义字符集
    writeln("\n--- 9. 自定义字符集 ---");
    
    // 使用字符串创建字符集
    auto customChars = unicode("abc123");
    writeln("自定义字符集大小: ", customChars.length);
    
    writeln("'a' 在自定义集中: ", customChars.contains('a'));
    writeln("'1' 在自定义集中: ", customChars.contains('1'));
    writeln("'x' 在自定义集中: ", customChars.contains('x'));
    
    // 10. 验证集合操作
    writeln("\n--- 10. 集合操作 ---");
    
    auto lettersAndNumbers = letters | numbers;
    writeln("字母和数字并集大小: ", lettersAndNumbers.length);
    
    auto lettersOnly = lettersAndNumbers - numbers;
    writeln("仅字母集合大小: ", lettersOnly.length);
    
    writeln("\n=== 验证完成 ===");
    writeln("std.uni 模块提供了丰富的 Unicode 处理功能：");
    writeln("  - 字符分类: isAlpha, isNumber, isPunctuation 等");
    writeln("  - 规范化: normalize 函数支持 NFC, NFD, NFKC, NFKD");
    writeln("  - Grapheme: byGrapheme, decodeGrapheme 等");
    writeln("  - CodepointSet: 使用 Unicode 属性或字符串创建");
    writeln("  - 集合操作: | (并集), - (差集), & (交集)");
    writeln("  - 性能优化: 内部使用 Trie 数据结构");
    writeln("  - UTF-8 安全: 与 std.utf 模块配合使用");
}
