module test_ner_bug;

import std.stdio;
import std.array;  // for walkLength
import etc.ltp.analyzer;

void main() {
    writeln("=== 测试 NER 实体提取 Bug ===\n");
    
    // 创建分析器
    auto analyzer = new LTPAnalyzer("model");
    
    // 测试句子
    string sentence = "我爱北京天安门";
    writeln("输入句子: ", sentence);
    writeln("句子字节长度: ", sentence.length);  // UTF-8 字节数
    writeln();
    
    // 分析
    auto result = analyzer.analyzeLocal(sentence);
    
    writeln("分词结果:");
    foreach (i, word; result.cws.words) {
        writeln("  [", i, "] ", word, " (字节长度: ", word.length, ")");
    }
    writeln();
    
    writeln("NER BIO 标注:");
    foreach (i, entity; result.ner.entities) {
        writeln("  [", i, "] ", result.cws.words[i], " -> ", entity);
    }
    writeln();
    
    // 测试统一接口
    auto unified = analyzer.analyze(sentence);
    
    writeln("统一接口提取的实体:");
    foreach (i, ne; unified.entities) {
        writeln("  [", i, "] 文本: '", ne.text, "'");
        writeln("       类型: ", ne.type);
        writeln("       偏移: ", ne.offset, " (期望: 4)");
        writeln("       长度: ", ne.length, " (期望: 6)");
        
        // 验证
        if (ne.offset != 4) {
            writeln("       ❌ 偏移错误！应该是 4（'我爱'占4字节）");
        } else {
            writeln("       ✓ 偏移正确");
        }
        
        if (ne.length != 6) {
            writeln("       ❌ 长度错误！应该是 6（'北京天安门'3个字符×2字节）");
        } else {
            writeln("       ✓ 长度正确");
        }
        writeln();
    }
    
    // 手动计算验证
    writeln("手动计算验证:");
    writeln("  '我' 字节长度: ", "我".length);  // 3
    writeln("  '爱' 字节长度: ", "爱".length);  // 3
    writeln("  '北京' 起始偏移: ", "我".length + "爱".length);  // 应该是 6
    writeln("  '北京天安门' 字节长度: ", "北京天安门".length);  // 应该是 9
}
