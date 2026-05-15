/+ dub.sdl:
    name "test"
    dependency "deimos-ltp" version="*" path="../"
+/

import std.stdio;
import std.string;
import std.format;
import etc.ltp.utils;

void main() {
    writeln("=== 测试过滤行为分析 ===");
    
    // 测试包含各种不可见字符的文本
    string testText = "第一句。\n第二句！\r第三句？\r\n第四句。";
    writeln("测试文本: \"", testText, "\"");
    
    // 步骤1：测试 strip() 函数的行为
    writeln("\n--- 步骤1：测试 strip() 函数 ---");
    string stripped = strip(testText);
    writeln("strip() 结果: \"", stripped, "\"");
    
    // 检查 strip() 是否移除了内部的控制字符
    bool hasNewline = stripped.indexOf('\n') >= 0;
    bool hasCarriageReturn = stripped.indexOf('\r') >= 0;
    
    writeln("strip() 后是否包含 \\n: ", hasNewline ? "是" : "否");
    writeln("strip() 后是否包含 \\r: ", hasCarriageReturn ? "是" : "否");
    
    // 步骤2：测试 splitSentencesPure 的行为
    writeln("\n--- 步骤2：测试 splitSentencesPure 函数 ---");
    auto sentences = splitSentencesPure(testText);
    
    writeln("splitSentencesPure 结果:");
    foreach (i, sentence; sentences) {
        writeln("  [", i + 1, "]: \"", sentence, "\"");
        
        // 检查每个句子是否包含控制字符
        bool sentenceHasNewline = sentence.indexOf('\n') >= 0;
        bool sentenceHasCarriageReturn = sentence.indexOf('\r') >= 0;
        
        if (sentenceHasNewline || sentenceHasCarriageReturn) {
            writeln("    ❌ 包含控制字符");
        } else {
            writeln("    ✅ 不包含控制字符");
        }
    }
    
    // 步骤3：分析句子分割过程
    writeln("\n--- 步骤3：分析句子分割过程 ---");
    writeln("句子分割是基于标点符号进行的，控制字符不在标点符号列表中");
    writeln("因此控制字符会被当作普通字符处理，但在句子边界处被分割");
    
    // 步骤4：测试一个特殊案例
    writeln("\n--- 步骤4：测试特殊案例 ---");
    string specialText = "第一句\n。第二句！第三句？";
    writeln("特殊文本: \"", specialText, "\"");
    
    auto specialSentences = splitSentencesPure(specialText);
    writeln("特殊文本处理结果:");
    foreach (i, sentence; specialSentences) {
        writeln("  [", i + 1, "]: \"", sentence, "\"");
        
        bool specialHasNewline = sentence.indexOf('\n') >= 0;
        if (specialHasNewline) {
            writeln("    ❌ 包含换行符");
        } else {
            writeln("    ✅ 不包含换行符");
        }
    }
}
