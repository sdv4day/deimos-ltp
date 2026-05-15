/+ dub.sdl:
    name "test"
    dependency "deimos-ltp" version="*" path="../"
+/

import std.stdio;
import std.string;
import std.format;
import etc.ltp.utils;

void main() {
    writeln("=== 测试换行符过滤功能 ===");
    
    // 测试包含换行符的文本
    string testText = "第一句。\n第二句！\r第三句？\r\n第四句。";
    writeln("测试文本: \"", testText, "\"");
    
    // 显示原始文本中的每个字符
    writeln("\n原始文本字符分析:");
    foreach (i, dchar c; testText) {
        if (c == '\n') {
            writeln("  [", i, "]: '\\n' (换行符)");
        } else if (c == '\r') {
            writeln("  [", i, "]: '\\r' (回车符)");
        } else if (c == '\t') {
            writeln("  [", i, "]: '\\t' (制表符)");
        } else {
            writeln("  [", i, "]: '", c, "'");
        }
    }
    
    // 使用 splitSentencesPure 处理
    auto sentences = splitSentencesPure(testText);
    
    writeln("\n处理后的句子:");
    foreach (i, sentence; sentences) {
        writeln("  [", i + 1, "]: \"", sentence, "\"");
        writeln("    长度: ", sentence.length);
        
        // 检查句子中是否包含换行符或回车符
        bool hasNewline = sentence.indexOf('\n') >= 0;
        bool hasCarriageReturn = sentence.indexOf('\r') >= 0;
        bool hasTab = sentence.indexOf('\t') >= 0;
        
        if (hasNewline || hasCarriageReturn || hasTab) {
            writeln("    ❌ 包含不可见字符:");
            if (hasNewline) writeln("      - 包含 \\n");
            if (hasCarriageReturn) writeln("      - 包含 \\r");
            if (hasTab) writeln("      - 包含 \\t");
        } else {
            writeln("    ✅ 不包含不可见字符");
        }
    }
    
    // 测试更复杂的情况
    writeln("\n--- 测试复杂情况 ---");
    string complexText = "  第一句。\n  第二句！\r\n  第三句？  ";
    writeln("复杂文本: \"", complexText, "\"");
    
    auto complexSentences = splitSentencesPure(complexText);
    writeln("处理结果:");
    foreach (i, sentence; complexSentences) {
        writeln("  [", i + 1, "]: \"", sentence, "\"");
        
        // 显示句子的十六进制表示
        writeln("    十六进制: ");
        foreach (ubyte b; sentence) {
            write(format("%02X ", b));
        }
        writeln();
    }
}
