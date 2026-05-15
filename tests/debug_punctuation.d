/+ dub.sdl:
    name "test"
    dependency "deimos-ltp" version="*" path="../"
+/

import std.stdio;
import std.utf;
import std.range;
import std.format;
import etc.ltp.utils;

void main() {
    writeln("=== 调试标点符号处理 ===");
    
    // 测试用例
    string testText = "每年的三四月间，";
    writeln("测试文本: \"", testText, "\"");
    writeln("文本长度: ", testText.length);
    
    // 显示每个字符
    writeln("\n字符分析:");
    foreach (i, dchar c; testText.byCodePoint.enumerate) {
        writeln("  [", i, "]: '", c, "' (U+", format("%04X", cast(uint)c), ")");
    }
    
    // 测试 isZhPunctuation 函数
    writeln("\n测试 isZhPunctuation:");
    foreach (dchar c; testText.byCodePoint) {
        bool isZhPunct = isZhPunctuation(c);
        writeln("  '", c, "' isZhPunctuation: ", isZhPunct);
    }
    
    // 测试 splitSentencesPure
    writeln("\n测试 splitSentencesPure:");
    auto sentences = splitSentencesPure(testText);
    writeln("结果数量: ", sentences.length);
    foreach (i, sentence; sentences) {
        writeln("  [", i + 1, "]: \"", sentence, "\"");
        writeln("    长度: ", sentence.length);
        
        // 显示句子中的每个字符
        writeln("    字符:");
        foreach (j, dchar c; sentence.byCodePoint.enumerate) {
            writeln("      [", j, "]: '", c, "' (U+", format("%04X", cast(uint)c), ")");
        }
    }
}
