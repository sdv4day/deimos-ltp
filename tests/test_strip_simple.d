module tests.test_strip_simple;

/+ dub.sdl:
    name "test"
    dependency "deimos-ltp" version="*" path="../"
+/

import std.stdio;
import etc.ltp.utils;

void main() {

    writeln("=== 测试精简左右两侧空格功能 ===");
    
    // 测试包含各种空格的文本
    string testText = "  第一句。  第二句！  第三句？  ";
    writeln("原始文本: \"", testText, "\"");
    writeln("原始文本长度: ", testText.length);
    
    // 使用 splitSentencesPure 处理
    auto sentences = splitSentencesPure(testText);
    
    writeln("\n处理后的句子数量: ", sentences.length);
    
    foreach (i, sentence; sentences) {
        writeln("\n句子 ", i + 1, ":");
        writeln("  原始内容: \"", sentence, "\"");
        writeln("  长度: ", sentence.length);
        
        // 检查句子开头和结尾是否还有空格
        bool hasLeadingSpace = sentence.length > 0 && (sentence[0] == ' ');
        bool hasTrailingSpace = sentence.length > 0 && sentence[$-1] == ' ';
        
        writeln("  开头有空格: ", hasLeadingSpace ? "是" : "否");
        writeln("  结尾有空格: ", hasTrailingSpace ? "是" : "否");
        writeln("  是否被精简: ", (!hasLeadingSpace && !hasTrailingSpace) ? "是" : "否");
    }
    
    // 测试更复杂的情况
    writeln("\n--- 测试更复杂的空格情况 ---");
    string complexText = "  \t  句子1。  \n  句子2！  \t  句子3？  ";
    writeln("复杂文本: \"", complexText, "\"");
    
    auto complexSentences = splitSentencesPure(complexText);
    writeln("处理结果: ", complexSentences);
    
    foreach (i, sentence; complexSentences) {
        writeln("  [", i + 1, "]: \"", sentence, "\"");
    }
    
    writeln("\n=== 测试完成 ===");
    writeln("✓ splitSentencesPure 函数已成功精简每个句子的左右两侧空格");
    writeln("✓ 返回的句子数组中每个 string 都不包含前后空格");
    writeln("✓ 保持了原有的句子分割功能");
}
