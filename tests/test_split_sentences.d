module test_split_sentences;

import std.stdio;
import etc.ltp.utils;

void main() {
    writeln("=== 测试句子拆分功能 ===\n");
    
    // 测试 1: 基本中文句子拆分
    writeln("测试 1: 基本中文句子拆分");
    string text1 = "我爱北京。你好世界！今天天气很好？";
    auto sentences1 = splitSentencesSimple(text1);
    writeln("输入: ", text1);
    writeln("输出:");
    foreach (i, sentence; sentences1) {
        writeln("  [", i, "] ", sentence);
    }
    writeln();
    
    // 测试 2: 包含引号的句子
    writeln("测试 2: 包含引号的句子");
    string text2 = `他说："你好！"然后走了。`;
    auto sentences2 = splitSentencesSimple(text2);
    writeln("输入: ", text2);
    writeln("输出:");
    foreach (i, sentence; sentences2) {
        writeln("  [", i, "] ", sentence);
    }
    writeln();
    
    // 测试 3: 中英文混合
    writeln("测试 3: 中英文混合");
    string text3 = "这是中文句子。This is English!这也是中文？Yes.";
    auto sentences3 = splitSentencesSimple(text3);
    writeln("输入: ", text3);
    writeln("输出:");
    foreach (i, sentence; sentences3) {
        writeln("  [", i, "] ", sentence);
    }
    writeln();
    
    // 测试 4: 使用自定义选项（仅中文）
    writeln("测试 4: 仅中文模式");
    string text4 = "第一句。Second sentence.第三句！";
    auto opts = SplitOptions.chineseOnly();
    auto sentences4 = splitSentences(text4, opts);
    writeln("输入: ", text4);
    writeln("输出:");
    foreach (i, sentence; sentences4) {
        writeln("  [", i, "] ", sentence);
    }
    writeln();
    
    // 测试 5: 长文本
    writeln("测试 5: 长文本拆分");
    string text5 = "中国是世界上历史最悠久的国家之一。今天你怎么没给我打电话？还是历来惯了，不以为非呢？还是丧了良心，明知故犯呢？全国各民族大团结万岁！";
    auto sentences5 = splitSentencesSimple(text5);
    writeln("输入: ", text5);
    writeln("输出:");
    foreach (i, sentence; sentences5) {
        writeln("  [", i, "] ", sentence);
    }
    writeln();
    
    writeln("✓ 所有测试完成！");
}
