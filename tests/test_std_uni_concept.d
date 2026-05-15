module tests.test_std_uni_concept;

/**
 * 使用 std.uni 模块的概念验证
 * 验证 D 语言标准库的 Unicode 处理能力
 */
import std.stdio;
import std.uni;

void main() {
    writeln("=== std.uni 模块概念验证 ===");
    
    // 1. 验证 unicode() 函数创建 CodepointSet
    writeln("\n--- 1. CodepointSet 创建 ---");
    auto zhQuotes = unicode('"') | unicode('"');
    writeln("中文引号集: ", zhQuotes.length, " 个字符");
    
    auto enQuotes = unicode('"') | unicode('\'');
    writeln("英文引号集: ", enQuotes.length, " 个字符");
    
    auto brackets = unicode('(') | unicode(')') | unicode('[') | unicode(']') | unicode('{') | unicode('}');
    writeln("括号集: ", brackets.length, " 个字符");
    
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
    
    writeln("\n=== 验证完成 ===");
    writeln("std.uni 模块提供了丰富的 Unicode 处理功能：");
    writeln("  - CodepointSet: 高效的字符集操作");
    writeln("  - 字符分类: isAlpha, isNumber, isPunctuation 等");
    writeln("  - 规范化: normalize 函数支持 NFC, NFD, NFKC, NFKD");
    writeln("  - Grapheme: byGrapheme, decodeGrapheme 等");
    writeln("  - 性能优化: 内部使用 Trie 数据结构");
    writeln("  - UTF-8 安全: 与 std.utf 模块配合使用");
}
