/**
 * 测试括号字符串的切分行为
 * 专门分析 {abc}<aaa> 这种情况
 */
import std.stdio;
import std.string;
import std.algorithm;
import std.algorithm.searching;
import std.format;

version(Windows){
    import core.sys.windows.windows;
}

/**
 * 句子拆分选项
 */
struct SplitOptions {
    bool useZh;                // 使用中文标点识别
    bool useEn;                // 使用英文标点识别
    bool bracketAsEntity;      // 将括号内容视为实体（不拆分）
    bool zhQuoteAsEntity;      // 将中文引号内容视为实体
    bool enQuoteAsEntity;      // 将英文引号内容视为实体
    
    static SplitOptions defaultOptions() {
        SplitOptions opts;
        opts.useZh = true;
        opts.useEn = true;
        opts.bracketAsEntity = true;
        opts.zhQuoteAsEntity = true;
        opts.enQuoteAsEntity = true;
        return opts;
    }
    
    static SplitOptions noBrackets() {
        SplitOptions opts;
        opts.useZh = true;
        opts.useEn = true;
        opts.bracketAsEntity = false;  // 不将括号内容视为实体
        opts.zhQuoteAsEntity = true;
        opts.enQuoteAsEntity = true;
        return opts;
    }
}

/**
 * 简化版的句子拆分函数，用于测试括号处理
 */
string[] testSplitSentences(string text, SplitOptions options = SplitOptions.defaultOptions()) {
    if (text.length == 0) {
        return [];
    }
    
    string[] result;
    size_t start = 0;
    
    // 跟踪成对符号的状态
    int bracketLevel = 0;
    
    writeln("开始分析文本: \"", text, "\"");
    
    foreach (i, dchar c; text) {
        writeln("  位置 ", i, ": 字符 '", c, "' (Unicode: ", cast(int)c, ")");
        
        // 处理括号
        if (options.bracketAsEntity) {
            if (c == '{' || c == '[' || c == '(' || c == '<') {
                bracketLevel++;
                writeln("    -> 遇到开括号，bracketLevel = ", bracketLevel);
            } else if (c == '}' || c == ']' || c == ')' || c == '>') {
                bracketLevel = max(0, bracketLevel - 1);
                writeln("    -> 遇到闭括号，bracketLevel = ", bracketLevel);
            }
        }
        
        // 检查是否为句子结束符
        bool isEnding = (c == '。' || c == '！' || c == '？' || c == '；' || 
                         c == '.' || c == '!' || c == '?' || c == ';');
        
        if (isEnding) {
            writeln("    -> 遇到句子结束符");
            
            // 如果是结束符且不在括号内部
            if (bracketLevel == 0) {
                writeln("    -> 不在括号内，可以分割句子");
                string sentence = text[start..i+1];
                sentence = sentence.strip();
                
                if (sentence.length > 0) {
                    writeln("    -> 提取句子: \"", sentence, "\"");
                    result ~= sentence;
                }
                start = i + 1;
            } else {
                writeln("    -> 在括号内，不分割句子");
            }
        }
    }
    
    // 处理最后一段
    if (start < text.length) {
        string lastSentence = text[start..$].strip();
        if (lastSentence.length > 0) {
            writeln("  -> 处理最后一段: \"", lastSentence, "\"");
            result ~= lastSentence;
        }
    }
    
    return result;
}

void main() {
    version(Windows){
        SetConsoleCP(65001);
        SetConsoleOutputCP(65001);
    }
    
    writeln("=== 测试括号字符串切分行为 ===");
    
    // 测试用例
    string[] testCases = [
        "{abc}<aaa>",                    // 纯括号，无标点
        "{abc}<aaa>。",                  // 括号后加句号
        "这是{abc}<aaa>测试。",           // 括号在句子中间
        "这是{abc}<aaa>。测试",           // 括号后句号，然后更多内容
        "第一句。{abc}<aaa>第二句！",       // 括号在两句之间
        "{abc}。{aaa}！",                 // 多个括号句子
        "嵌套{abc{def}<aaa>}测试。",       // 嵌套括号
        "不匹配{abc<aaa>测试。",           // 不匹配括号
        "英文{test}<html>split.",        // 英文内容
    ];
    
    foreach (i, testCase; testCases) {
        writeln("\n--- 测试用例 ", i + 1, " ---");
        writeln("输入: \"", testCase, "\"");
        
        // 测试默认配置（括号作为实体）
        writeln("\n默认配置（括号作为实体）:");
        auto defaultOpts = SplitOptions.defaultOptions();
        auto defaultResult = testSplitSentences(testCase, defaultOpts);
        writeln("结果: ", defaultResult.length, " 个句子");
        foreach (j, sentence; defaultResult) {
            writeln("  [", j, "]: \"", sentence, "\"");
        }
        
        // 测试无括号保护配置
        writeln("\n无括号保护配置:");
        auto noBracketOpts = SplitOptions.noBrackets();
        auto noBracketResult = testSplitSentences(testCase, noBracketOpts);
        writeln("结果: ", noBracketResult.length, " 个句子");
        foreach (j, sentence; noBracketResult) {
            writeln("  [", j, "]: \"", sentence, "\"");
        }
        
        writeln("\n" ~ "==================================================");
    }
}
