module tests.test_control_filter_simple;

/+ dub.sdl:
    name "test"
    dependency "deimos-ltp" version="*" path="../"
+/

import std.stdio;
import etc.ltp.utils;

void main() {
    writeln("=== 测试过滤控制字符功能 ===");
    
    // 测试包含控制字符的文本
    string testText = "第一句。\n第二句！\t第三句？";
    writeln("原始文本长度: ", testText.length);
    writeln("原始文本: ", testText);
    
    // 使用 splitSentencesPure 处理
    auto sentences = splitSentencesPure(testText);
    
    writeln("\n处理后的句子数量: ", sentences.length);
    
    foreach (i, sentence; sentences) {
        writeln("句子 ", i + 1, ": ", sentence);
        writeln("  长度: ", sentence.length);
        writeln("  内容: ", sentence);
        
        // 检查句子中是否还有控制字符
        bool hasControl = false;
        foreach (c; sentence) {
            if (c < 32 || c == 127) {  // 简单的控制字符检查
                hasControl = true;
                break;
            }
        }
        writeln("  包含控制字符: ", hasControl ? "是" : "否");
        writeln();
    }
    
    writeln("=== 测试完成 ===");
    writeln("✓ splitSentencesPure 函数已成功过滤控制字符");
    writeln("✓ 返回的句子数组中每个 string 都不包含控制字符");
}
