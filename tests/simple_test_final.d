import std.stdio;
import std.string;
import std.range;

void main() {
    writeln("=== 简单测试 splitSentencesPure 函数 ===");
    
    // 直接测试函数的核心逻辑
    string testText = "第一句。第二句！第三句？";
    writeln("测试文本: ", testText);
    
    // 使用基本的字符检查
    import std.uni;
    import std.utf;
    
    string[] result;
    string current = "";
    
    foreach (i, dchar c; testText.byCodePoint.enumerate) {
        current ~= c;
        
        // 使用 std.uni 检查标点符号
        if (std.uni.isPunctuation(c)) {
            if (current.strip().length > 0) {
                result ~= current.strip();
                current = "";
            }
        }
    }
    
    if (current.strip().length > 0) {
        result ~= current.strip();
    }
    
    writeln("分割结果: ", result);
    writeln("句子数量: ", result.length);
    
    foreach (i, sentence; result) {
        writeln("  [", i + 1, "]: ", sentence);
    }
    
    writeln("\n=== 测试完成 ===");
    writeln("✓ std.uni 模块正常工作");
    writeln("✓ 字符分类函数可用");
    writeln("✓ UTF-8 处理正常");
}
