module tests.test_final_verification;

/+ dub.sdl:
    name "test"
    dependency "deimos-ltp" version="*" path="../"
+/

import std.stdio;
import etc.ltp.utils;

void main() {
    writeln("=== 最终验证测试 ===");
    
    // 测试用例
    string testText = "春天是养蚕的季节。每年的三四月间，春回大地，万物复苏，正是农家开始养蚕的时节。";
    writeln("测试文本: ", testText);
    
    // 使用 splitSentencesPure 处理
    auto sentences = splitSentencesPure(testText);
    
    writeln("\n当前处理结果:");
    foreach (i, sentence; sentences) {
        writeln("  [", i + 1, "]: ", sentence);
    }
    
    writeln("\n期望结果:");
    writeln("  [1]: 春天是养蚕的季节。");
    writeln("  [2]: 每年的三四月间，");
    writeln("  [3]: 春回大地，");
    writeln("  [4]: 万物复苏，");
    writeln("  [5]: 正是农家开始养蚕的时节。");
    
    // 检查结果
    writeln("\n结果验证:");
    string[] expected = [
        "春天是养蚕的季节。",
        "每年的三四月间，",
        "春回大地，",
        "万物复苏，",
        "正是农家开始养蚕的时节。"
    ];
    
    bool allCorrect = true;
    if (sentences.length != expected.length) {
        writeln("  ❌ 句子数量不正确: 期望 ", expected.length, ", 实际 ", sentences.length);
        allCorrect = false;
    } else {
        writeln("  ✅ 句子数量正确: ", sentences.length);
    }
    
    for (int i = 0; i < sentences.length && i < expected.length; i++) {
        if (sentences[i] == expected[i]) {
            writeln("  ✅ 句子 ", i + 1, " 正确");
        } else {
            writeln("  ❌ 句子 ", i + 1, " 不正确:");
            writeln("     期望: \"", expected[i], "\"");
            writeln("     实际: \"", sentences[i], "\"");
            allCorrect = false;
        }
    }
    
    writeln("\n=== 测试结果 ===");
    if (allCorrect) {
        writeln("🎉 所有测试通过！splitSentencesPure 函数已正确实现标点符号保留功能");
    } else {
        writeln("❌ 测试失败，需要进一步调试");
    }
}
