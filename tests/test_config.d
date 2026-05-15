module test_config;

/**
 * LTPAnalyzer 配置示例
 * 演示如何使用不同的模型配置
 */
import std.stdio;
import std.datetime.stopwatch;
import etc.ltp.analyzer;

void main() {
    writeln("=== LTPAnalyzer 配置示例 ===\n");
    
    // 示例 1: 加载所有模型（默认）
    writeln("1. 加载所有模型（CWS + POS + NER）");
    {
        auto sw = StopWatch(AutoStart.yes);
        auto analyzer = new LTPAnalyzer("model");
        sw.stop();
        writeln("   加载时间: ", sw.peek().total!"msecs", " ms");
        
        auto result = analyzer.analyze("我爱北京天安门");
        writeln("   分词: ", result.cws.words);
        writeln("   词性: ", result.pos.pos);
        writeln("   实体: ", result.ner.entities);
        writeln();
    }
    
    // 示例 2: 只加载分词模型（最快）
    writeln("2. 只加载分词模型（CWS only）");
    {
        auto sw = StopWatch(AutoStart.yes);
        auto config = LTPConfig.cwsOnly();
        auto analyzer = new LTPAnalyzer("model", config);
        sw.stop();
        writeln("   加载时间: ", sw.peek().total!"msecs", " ms");
        
        auto result = analyzer.analyze("我爱北京天安门");
        writeln("   分词: ", result.cws.words);
        writeln("   词性: (未加载)");
        writeln("   实体: (未加载)");
        writeln();
    }
    
    // 示例 3: 加载分词+词性
    writeln("3. 加载分词+词性（CWS + POS）");
    {
        auto sw = StopWatch(AutoStart.yes);
        auto config = LTPConfig.cwsAndPos();
        auto analyzer = new LTPAnalyzer("model", config);
        sw.stop();
        writeln("   加载时间: ", sw.peek().total!"msecs", " ms");
        
        auto result = analyzer.analyze("我爱北京天安门");
        writeln("   分词: ", result.cws.words);
        writeln("   词性: ", result.pos.pos);
        writeln("   实体: (未加载)");
        writeln();
    }
    
    // 示例 4: 自定义配置
    writeln("4. 自定义配置（只加载 CWS 和 NER，跳过 POS）");
    {
        auto sw = StopWatch(AutoStart.yes);
        LTPConfig config;
        config.enableCWS = true;
        config.enablePOS = false;  // 不加载 POS
        config.enableNER = true;   // 加载 NER（但会因为缺少 POS 而无法使用）
        auto analyzer = new LTPAnalyzer("model", config);
        sw.stop();
        writeln("   加载时间: ", sw.peek().total!"msecs", " ms");
        
        auto result = analyzer.analyze("我爱北京天安门");
        writeln("   分词: ", result.cws.words);
        writeln("   词性: (未加载)");
        writeln("   实体: ", result.ner.entities, " (空，因为 NER 需要 POS)");
        writeln();
    }
    
    writeln("=== 性能对比总结 ===");
    writeln("- 全模型加载: 最完整的功能，但启动最慢");
    writeln("- 仅 CWS:     最快的启动速度，适合只需要分词的场景");
    writeln("- CWS+POS:    平衡方案，适合需要词性的场景");
    writeln("- 自定义:     根据实际需求灵活配置");
    writeln();
    writeln("线程安全性说明:");
    writeln("- Model* 指针本身是线程安全的（Rust 实现保证）");
    writeln("- 但 analyze() 方法内部使用了共享的 CallbackData");
    writeln("- 建议: 多线程环境下，每个线程创建独立的 LTPAnalyzer 实例");
}
