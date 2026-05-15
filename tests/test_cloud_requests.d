/+ dub.sdl:
    name "testAAA"
    dependency "deimos-ltp" version="*" path="."
+/
/**
 * LTP 在线分析器测试程序
 * 使用 requests 库
 */
import std.stdio;
import std.format;
import std.json;
import etc.ltp.ltpcloud;

void main() {
    writeln("=== LTP 在线分析器测试 (requests 库) ===\n");
    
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
        
        // 测试 2: JSON 输出
        writeln("2. JSON 格式输出");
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
