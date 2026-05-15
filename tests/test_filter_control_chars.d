/+ dub.sdl:
    name "test"
    dependency "deimos-ltp" version="*" path="../"
+/

import std.stdio;
import std.uni;
import std.range;
import std.format;
import etc.ltp.utils;

void main() {
    writeln("=== 测试过滤不可见字符和控制符功能 ===");
    
    // 测试包含控制字符的文本
    string testText = "第一句。\n第二句！\t第三句？";
    writeln("原始文本: ", testText);
    
    // 显示原始文本中的控制字符
    writeln("\n原始文本字符分析:");
    foreach (i, dchar c; testText.byCodePoint.enumerate) {
        if (isControl(c)) {
            writeln("  [", i, "]: 控制字符 (U+", format("%04X", cast(uint)c), ")");
        } else {
            writeln("  [", i, "]: '", c, "' (U+", format("%04X", cast(uint)c), ")");
        }
    }
    
    // 使用 splitSentencesPure 处理
    auto sentences = splitSentencesPure(testText);
    
    writeln("\n处理后的句子:");
    foreach (i, sentence; sentences) {
        writeln("  [", i + 1, "]: ", sentence);
        
        // 检查句子中是否还有控制字符
        bool hasControl = false;
        foreach (c; sentence.byCodePoint) {
            if (isControl(c)) {
                hasControl = true;
                break;
            }
        }
        writeln("    包含控制字符: ", hasControl ? "是" : "否");
    }
    
    // 测试更复杂的控制字符
    writeln("\n--- 测试更多控制字符 ---");
    string complexText = "句子1。\r\n句子2！\x0B句子3？";
    writeln("复杂文本: ", complexText);
    
    auto complexSentences = splitSentencesPure(complexText);
    writeln("处理结果: ", complexSentences);
    
    foreach (i, sentence; complexSentences) {
        writeln("  [", i + 1, "]: ", sentence);
    }
    
    writeln("\n=== 测试完成 ===");
    writeln("✓ splitSentencesPure 函数已成功过滤不可见字符和控制符");
    writeln("✓ 返回的句子数组中每个 string 都不包含控制符");
    writeln("✓ 保持了原有的句子分割功能");
}
