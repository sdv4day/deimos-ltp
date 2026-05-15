module test_interface;

/**
 * 统一接口测试程序
 * 
 * 演示如何使用 ILTPAnalyzer 接口在本地和云端分析器之间切换
 */
import std.stdio;
import std.format;
import etc.ltp.iface;
import etc.ltp.analyzer;      // 本地分析器
// import etc.ltp.ltpcloud;   // 云端分析器（需要网络连接）

void main() {
    writeln("=== LTP 统一接口测试 ===\n");
    
    // 测试 1: 使用本地分析器
    testLocalAnalyzer();
    
    // 测试 2: 使用云端分析器（可选，需要网络）
    // testCloudAnalyzer();
    
    // 测试 3: 通过接口切换
    testInterfaceSwitching();
}

/**
 * 测试本地分析器
 */
void testLocalAnalyzer() {
    writeln("1. 测试本地分析器");
    writeln("   " ~ "-".repeat(50));
    
    try {
        // 直接创建本地分析器
        auto analyzer = new LTPAnalyzer("model");
        
        // 分析句子
        string sentence = "我爱北京天安门";
        writeln("   句子: ", sentence);
        
        UnifiedAnalysisResult result = analyzer.analyze(sentence);
        
        // 输出结果
        writeln("\n   分词结果 (", result.words.length, " 个词):");
        foreach (i, word; result.words) {
            writef("     %2d. %-8s", i+1, word.text);
            if (word.pos.length > 0) {
                writef("  词性: %-4s", word.pos);
            }
            if (word.entity.length > 0 && word.entity != "O") {
                writef("  实体: %s", word.entity);
            }
            writeln();
        }
        
        if (result.entities.length > 0) {
            writeln("\n   命名实体 (", result.entities.length, " 个):");
            foreach (i, entity; result.entities) {
                writef("     %2d. %-12s  类型: %-4s  位置: %d-%d\n",
                    i+1, entity.text, entity.type, 
                    entity.offset, entity.offset + entity.length);
            }
        }
        
        writeln("\n   JSON 输出:");
        writeln("   ", result.toJSON().toString()[0..min(100, result.toJSON().toString().length)], "...");
        
        writeln("\n   ✓ 本地分析器测试成功\n");
    } catch (Exception e) {
        writeln("   ✗ 本地分析器测试失败: ", e.msg, "\n");
    }
}

/**
 * 测试云端分析器
 */
void testCloudAnalyzer() {
    writeln("2. 测试云端分析器");
    writeln("   " ~ "-".repeat(50));
    
    try {
        // 创建云端分析器
        auto analyzer = new LTPAnalyzerCloud();
        
        // 可选：设置代理
        // analyzer.setProxy("http://127.0.0.1:7890");
        
        // 分析句子
        string sentence = "我爱北京天安门";
        writeln("   句子: ", sentence);
        
        UnifiedAnalysisResult result = analyzer.analyze(sentence);
        
        // 输出结果
        writeln("\n   分词结果 (", result.words.length, " 个词):");
        foreach (i, word; result.words) {
            writef("     %2d. %-8s", i+1, word.text);
            if (word.pos.length > 0) {
                writef("  词性: %-4s", word.pos);
            }
            if (word.relation.length > 0) {
                writef("  依存: %-10s", word.relation);
            }
            writeln();
        }
        
        if (result.entities.length > 0) {
            writeln("\n   命名实体 (", result.entities.length, " 个):");
            foreach (i, entity; result.entities) {
                writef("     %2d. %-12s  类型: %-4s  位置: %d-%d\n",
                    i+1, entity.text, entity.type, 
                    entity.offset, entity.offset + entity.length);
            }
        }
        
        writeln("\n   ✓ 云端分析器测试成功\n");
    } catch (Exception e) {
        writeln("   ✗ 云端分析器测试失败: ", e.msg, "\n");
    }
}

/**
 * 测试通过接口切换分析器
 */
void testInterfaceSwitching() {
    writeln("3. 测试接口切换");
    writeln("   " ~ "-".repeat(50));
    
    string sentence = "清华大学位于北京";
    writeln("   句子: ", sentence);
    
    // 使用接口引用，可以灵活切换实现
    ILTPAnalyzer[] analyzers;
    
    // 添加本地分析器
    try {
        auto localAnalyzer = new LTPAnalyzer("model");
        analyzers ~= localAnalyzer;
        writeln("\n   ✓ 已加载本地分析器");
    } catch (Exception e) {
        writeln("\n   ✗ 本地分析器加载失败: ", e.msg);
    }
    
    // 添加云端分析器（可选）
    // try {
    //     auto cloudAnalyzer = new LTPAnalyzerCloud();
    //     analyzers ~= cloudAnalyzer;
    //     writeln("   ✓ 已加载云端分析器");
    // } catch (Exception e) {
    //     writeln("   ✗ 云端分析器加载失败: ", e.msg);
    // }
    
    // 遍历所有分析器进行测试
    writeln("\n   分析结果对比:");
    foreach (analyzer; analyzers) {
        writeln("\n   [", analyzer.analyzerType().toUpper(), "] 分析器:");
        
        try {
            UnifiedAnalysisResult result = analyzer.analyze(sentence);
            
            writef("     分词数: %d, 实体数: %d\n", 
                result.words.length, result.entities.length);
            
            write("     分词: ");
            string[] words = result.getWords();
            writeln(words.join(" / "));
            
            if (result.entities.length > 0) {
                write("     实体: ");
                foreach (i, entity; result.entities) {
                    if (i > 0) write(", ");
                    writef("%s(%s)", entity.text, entity.type);
                }
                writeln();
            }
        } catch (Exception e) {
            writeln("     错误: ", e.msg);
        }
    }
    
    writeln("\n   ✓ 接口切换测试完成\n");
}

/**
 * 批量分析测试
 */
void testBatchAnalysis() {
    writeln("4. 测试批量分析");
    writeln("   " ~ "-".repeat(50));
    
    try {
        auto analyzer = new LTPAnalyzer("model");
        
        string[] sentences = [
            "我爱北京",
            "清华大学很好",
            "人工智能发展迅速"
        ];
        
        writeln("   待分析句子数: ", sentences.length);
        
        UnifiedAnalysisResult[] results = analyzer.analyzeBatch(sentences);
        
        writeln("\n   分析结果:");
        foreach (i, result; results) {
            writef("     %d. [%s] 分词: %d 个, 实体: %d 个\n",
                i+1,
                result.text,
                result.words.length,
                result.entities.length);
        }
        
        writeln("\n   ✓ 批量分析测试成功\n");
    } catch (Exception e) {
        writeln("   ✗ 批量分析测试失败: ", e.msg, "\n");
    }
}
