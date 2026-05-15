module test_cloud;

/**
 * LTP 在线分析器测试程序
 * 演示如何使用 LTPAnalyzerCloud
 */
import std.stdio;
import std.format;
import std.json;
import etc.ltp.ltpcloud;

void main() {
    writeln("=== LTP 在线分析器测试 ===\n");
    
    try {
        // 创建在线分析器实例
        auto analyzer = new LTPAnalyzerCloud();
        
        // 可选：设置代理
        // analyzer.setProxy("http://127.0.0.1:7890");
        
        // 测试 1: 分析单个句子
        writeln("1. 分析单个句子");
        {
            string sentence = "我爱北京天安门";
            writeln("   句子: ", sentence);
            
            auto result = analyzer.analyze(sentence);
            
            writeln("\n   分词结果:");
            foreach (word; result.words) {
                writeln(format("     %-8s 词性: %-4s  依存: %-10s  父节点: %d",
                    word.text,
                    word.pos,
                    word.relation,
                    word.parent
                ));
            }
            
            if (result.nes.length > 0) {
                writeln("\n   命名实体:");
                foreach (ne; result.nes) {
                    writeln(format("     %-8s 类型: %s", ne.text, ne.ne));
                }
            }
            
            writeln();
        }
        
        // 测试 2: 批量分析
        writeln("2. 批量分析多个句子");
        {
            string[] sentences = [
                "他叫汤姆去拿外衣。",
                "我喜欢学习自然语言处理。"
            ];
            
            writeln("   句子数量: ", sentences.length);
            
            auto results = analyzer.analyzeBatch(sentences);
            
            foreach (i, result; results) {
                writeln("\n   句子 ", i + 1, ": ", result.text);
                writeln("   分词: ");
                string[] words;
                foreach (word; result.words) {
                    words ~= word.text;
                }
                writeln("     ", words);
            }
            
            writeln();
        }
        
        // 测试 3: 输出 JSON 格式
        writeln("3. JSON 格式输出");
        {
            string sentence = "杜甫在北京大学教书";
            auto result = analyzer.analyze(sentence);
            
            JSONValue json = result.toJSON();
            writeln(json.toString());
            writeln();
        }
        
        writeln("=== 测试完成 ===");
        
    } catch (Exception e) {
        writeln("错误: ", e.msg);
        writeln("\n提示:");
        writeln("  - 检查网络连接");
        writeln("  - 确认 API 服务可用: https://ltp-ltp.hf.space");
        writeln("  - 如需代理，使用: analyzer.setProxy(\"http://proxy:port\")");
    }
}
