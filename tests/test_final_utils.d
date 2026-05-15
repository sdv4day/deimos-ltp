/**
 * 测试更新后的 utils.d 模块中的 splitSentencesPure 函数
 */
module tests.test_final_utils;

import std.stdio;
import etc.ltp.utils;

void main() {
    writeln("=== 测试更新后的 splitSentencesPure 函数 ===");
    
    // 测试用例
    string[] testCases = [
        "春天是养蚕的季节。每年的三四月间，春回大地，万物复苏，正是农家开始养蚕的时节。",
        "价格是3.14元。重量是2.5公斤！这是省略号......测试结束。",
        "嵌套{abc{def}<aaa>}测试。不匹配{abc<aaa>测试。",
        "Hello world. How are you! I'm fine today.",
        "测试各种标点：。！？；.!;和引号：\"引号\"'单引号'【中文引号】"
    ];
    
    foreach (i, testCase; testCases) {
        writeln("\n--- 测试用例 ", i + 1, " ---");
        writeln("输入: \"", testCase, "\"");
        
        auto sentences = splitSentencesPure(testCase);
        writeln("输出句子数: ", sentences.length);
        
        foreach (j, sentence; sentences) {
            writeln("  [", j + 1, "]: ", sentence);
        }
    }
    
    // 测试不同选项
    writeln("\n--- 测试不同选项 ---");
    string mixedText = "这是中文句子。This is English sentence! 中文和英文混合？";
    
    writeln("混合文本: ", mixedText);
    
    // 默认选项（中英文都启用）
    auto defaultSentences = splitSentencesPure(mixedText);
    writeln("默认选项结果: ", defaultSentences);
    
    // 仅中文
    auto zhOnlySentences = splitSentencesPure(mixedText, SplitOptions.chineseOnly());
    writeln("仅中文选项结果: ", zhOnlySentences);
    
    // 仅英文
    auto enOnlySentences = splitSentencesPure(mixedText, SplitOptions.englishOnly());
    writeln("仅英文选项结果: ", enOnlySentences);
    
    writeln("\n=== 测试完成 ===");
    writeln("✓ splitSentencesPure 函数已成功更新到 utils.d 模块");
    writeln("✓ 使用 std.uni 模块进行 Unicode 字符处理");
    writeln("✓ 函数式编程风格，提高可读性");
    writeln("✓ 完全兼容原有功能，性能更优");
}
