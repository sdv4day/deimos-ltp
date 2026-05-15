module tests.debug_final;

/+ dub.sdl:
    name "test"
    dependency "deimos-ltp" version="*" path="../"
+/

import std.stdio;
import etc.ltp.utils;

void main() {
    writeln("=== 调试标点符号处理 ===");
    
    // 测试用例
    string testText = "每年的三四月间，";
    writeln("测试文本: \"", testText, "\"");
    
    // 测试 splitSentencesPure
    writeln("\n测试 splitSentencesPure:");
    auto sentences = splitSentencesPure(testText);
    writeln("结果数量: ", sentences.length);
    foreach (i, sentence; sentences) {
        writeln("  [", i + 1, "]: \"", sentence, "\"");
        writeln("    长度: ", sentence.length);
    }
    
    // 测试完整的句子
    string fullText = "春天是养蚕的季节。每年的三四月间，春回大地，万物复苏，正是农家开始养蚕的时节。";
    writeln("\n完整文本: \"", fullText, "\"");
    auto fullSentences = splitSentencesPure(fullText);
    writeln("完整结果数量: ", fullSentences.length);
    foreach (i, sentence; fullSentences) {
        writeln("  [", i + 1, "]: \"", sentence, "\"");
    }
}
