/**
 * splitSentencesPure 函数测试用例（仅测试纯 D 实现）
 * 验证纯 D 语言实现的句子拆分功能
 */
import std.stdio;
import std.string;
import std.algorithm;
import std.algorithm.searching;

/**
 * 句子拆分选项
 */
struct SplitOptions {
    bool useZh;                // 使用中文标点识别
    bool useEn;                // 使用英文标点识别
    bool bracketAsEntity;      // 将括号内容视为实体（不拆分）
    bool zhQuoteAsEntity;      // 将中文引号内容视为实体
    bool enQuoteAsEntity;      // 将英文引号内容视为实体
    
    /**
     * 默认选项：启用所有功能
     */
    static SplitOptions defaultOptions() {
        SplitOptions opts;
        opts.useZh = true;
        opts.useEn = true;
        opts.bracketAsEntity = true;
        opts.zhQuoteAsEntity = true;
        opts.enQuoteAsEntity = true;
        return opts;
    }
    
    /**
     * 仅中文模式
     */
    static SplitOptions chineseOnly() {
        SplitOptions opts;
        opts.useZh = true;
        opts.useEn = false;
        opts.bracketAsEntity = true;
        opts.zhQuoteAsEntity = true;
        opts.enQuoteAsEntity = false;
        return opts;
    }
    
    /**
     * 仅英文模式
     */
    static SplitOptions englishOnly() {
        SplitOptions opts;
        opts.useZh = false;
        opts.useEn = true;
        opts.bracketAsEntity = true;
        opts.zhQuoteAsEntity = false;
        opts.enQuoteAsEntity = true;
        return opts;
    }
}

/**
 * 将长文本拆分为句子（纯 D 语言实现）
 */
string[] splitSentencesPure(string text, SplitOptions options = SplitOptions.defaultOptions()) {
    if (text.length == 0) {
        return [];
    }
    
    string[] result;
    size_t start = 0;
    
    // 跟踪成对符号的状态
    int zhQuoteLevel = 0;
    int enQuoteLevel = 0;
    int bracketLevel = 0;
    
    // 按字符遍历文本
    foreach (i, dchar c; text) {
        // 处理成对符号
        if (options.zhQuoteAsEntity) {
            if (c == '"' || c == '"') {
                zhQuoteLevel = (zhQuoteLevel + 1) % 2;
            }
        }
        
        if (options.enQuoteAsEntity) {
            if (c == '"' || c == '\'') {
                enQuoteLevel = (enQuoteLevel + 1) % 2;
            }
        }
        
        if (options.bracketAsEntity) {
            if (c == '(' || c == '【' || c == '《' || c == '[' || c == '{') {
                bracketLevel++;
            } else if (c == ')' || c == '】' || c == '》' || c == ']' || c == '}') {
                bracketLevel = max(0, bracketLevel - 1);
            }
        }
        
        // 检查是否为句子结束符
        bool isEnding = false;
        if (options.useZh && (c == '。' || c == '！' || c == '？' || c == '；')) {
            isEnding = true;
        } else if (options.useEn && (c == '.' || c == '!' || c == '?' || c == ';')) {
            isEnding = true;
        }
        
        // 如果是结束符且不在成对符号内部
        if (isEnding && zhQuoteLevel == 0 && enQuoteLevel == 0 && bracketLevel == 0) {
            // 检查是否为省略号或特殊情况
            bool isSpecialCase = false;
            
            // 检查省略号（中文……或英文...）
            if (i + 1 < text.length) {
                dchar next = text[i + 1];
                if ((c == '.' && next == '.') || (c == '。' && next == '。')) {
                    isSpecialCase = true;
                    // 跳过省略号的其余部分
                    size_t j = i + 1;
                    while (j < text.length && (text[j] == c || (c == '.' && text[j] == '.'))) {
                        j++;
                    }
                    i = j - 1; // 调整循环索引
                }
            }
            
            // 检查小数点（数字.数字）
            if (c == '.' && i > 0 && i + 1 < text.length) {
                dchar prev = text[i - 1];
                dchar next = text[i + 1];
                if (prev >= '0' && prev <= '9' && next >= '0' && next <= '9') {
                    isSpecialCase = true;
                }
            }
            
            if (!isSpecialCase) {
                // 提取句子（从 start 到当前位置 i+1）
                string sentence = text[start..i+1];
                sentence = sentence.strip(); // 去除首尾空白
                
                if (sentence.length > 0) {
                    result ~= sentence;
                }
                start = i + 1;
            }
        }
    }
    
    // 处理最后一段
    if (start < text.length) {
        string lastSentence = text[start..$].strip();
        if (lastSentence.length > 0) {
            result ~= lastSentence;
        }
    }
    
    return result;
}

void main() {
    writeln("=== splitSentencesPure 函数测试 ===");
    
    // 测试 1: 基本中文句子拆分
    testBasicChinese();
    
    // 测试 2: 基本英文句子拆分
    testBasicEnglish();
    
    // 测试 3: 中英文混合
    testMixedLanguage();
    
    // 测试 4: 引号处理
    testQuotes();
    
    // 测试 5: 括号处理
    testBrackets();
    
    // 测试 6: 省略号处理
    testEllipsis();
    
    // 测试 7: 小数点处理
    testDecimalPoints();
    
    // 测试 8: 空文本处理
    testEmptyText();
    
    // 测试 9: 自定义选项
    testCustomOptions();
    
    writeln("\n=== 所有测试完成 ===");
}

void testBasicChinese() {
    writeln("\n--- 测试 1: 基本中文句子拆分 ---");
    string text = "我爱北京。你好世界！今天天气很好？";
    auto sentences = splitSentencesPure(text);
    
    writeln("输入: ", text);
    writeln("输出: ");
    foreach (i, sentence; sentences) {
        writeln("  [", i, "]: ", sentence);
    }
    
    assert(sentences.length == 3);
    assert(sentences[0] == "我爱北京。");
    assert(sentences[1] == "你好世界！");
    assert(sentences[2] == "今天天气很好？");
    writeln("✓ 通过");
}

void testBasicEnglish() {
    writeln("\n--- 测试 2: 基本英文句子拆分 ---");
    string text = "Hello world. How are you! I'm fine?";
    auto sentences = splitSentencesPure(text);
    
    writeln("输入: ", text);
    writeln("输出: ");
    foreach (i, sentence; sentences) {
        writeln("  [", i, "]: ", sentence);
    }
    
    assert(sentences.length == 3);
    assert(sentences[0] == "Hello world.");
    assert(sentences[1] == "How are you!");
    assert(sentences[2] == "I'm fine?");
    writeln("✓ 通过");
}

void testMixedLanguage() {
    writeln("\n--- 测试 3: 中英文混合 ---");
    string text = "Hello 世界。今天天气很好！How are you?";
    auto sentences = splitSentencesPure(text);
    
    writeln("输入: ", text);
    writeln("输出: ");
    foreach (i, sentence; sentences) {
        writeln("  [", i, "]: ", sentence);
    }
    
    assert(sentences.length == 3);
    assert(sentences[0] == "Hello 世界。");
    assert(sentences[1] == "今天天气很好！");
    assert(sentences[2] == "How are you?");
    writeln("✓ 通过");
}

void testQuotes() {
    writeln("\n--- 测试 4: 引号处理 ---");
    string text = "他说\"你好世界\"。然后说\"再见\"！";
    auto sentences = splitSentencesPure(text);
    
    writeln("输入: ", text);
    writeln("输出: ");
    foreach (i, sentence; sentences) {
        writeln("  [", i, "]: ", sentence);
    }
    
    assert(sentences.length == 1);
    assert(sentences[0] == "他说\"你好世界\"。然后说\"再见\"！");
    writeln("✓ 通过");
}

void testBrackets() {
    writeln("\n--- 测试 5: 括号处理 ---");
    string text = "这是第一句。（这是括号内容）这是第二句！";
    auto sentences = splitSentencesPure(text);
    
    writeln("输入: ", text);
    writeln("输出: ");
    foreach (i, sentence; sentences) {
        writeln("  [", i, "]: ", sentence);
    }
    
    assert(sentences.length == 1);
    assert(sentences[0] == "这是第一句。（这是括号内容）这是第二句！");
    writeln("✓ 通过");
}

void testEllipsis() {
    writeln("\n--- 测试 6: 省略号处理 ---");
    string text = "第一句结束......第二句开始。第三句结束...";
    auto sentences = splitSentencesPure(text);
    
    writeln("输入: ", text);
    writeln("输出: ");
    foreach (i, sentence; sentences) {
        writeln("  [", i, "]: ", sentence);
    }
    
    assert(sentences.length == 2);
    assert(sentences[0] == "第一句结束......第二句开始。");
    assert(sentences[1] == "第三句结束...");
    writeln("✓ 通过");
}

void testDecimalPoints() {
    writeln("\n--- 测试 7: 小数点处理 ---");
    string text = "价格是3.14元。重量是2.5公斤！";
    auto sentences = splitSentencesPure(text);
    
    writeln("输入: ", text);
    writeln("输出: ");
    foreach (i, sentence; sentences) {
        writeln("  [", i, "]: ", sentence);
    }
    
    assert(sentences.length == 2);
    assert(sentences[0] == "价格是3.14元。");
    assert(sentences[1] == "重量是2.5公斤！");
    writeln("✓ 通过");
}

void testEmptyText() {
    writeln("\n--- 测试 8: 空文本处理 ---");
    string text = "";
    auto sentences = splitSentencesPure(text);
    
    writeln("输入: (空文本)");
    writeln("输出: ", sentences.length, " 个句子");
    
    assert(sentences.length == 0);
    writeln("✓ 通过");
}

void testCustomOptions() {
    writeln("\n--- 测试 9: 自定义选项 ---");
    string text = "中文句子。English sentence! 中文句子？";
    
    // 测试仅中文模式
    auto zhOnly = SplitOptions.chineseOnly();
    auto sentences = splitSentencesPure(text, zhOnly);
    
    writeln("输入: ", text);
    writeln("仅中文模式输出: ");
    foreach (i, sentence; sentences) {
        writeln("  [", i, "]: ", sentence);
    }
    
    assert(sentences.length == 2);
    assert(sentences[0] == "中文句子。English sentence! ");
    assert(sentences[1] == "中文句子？");
    
    // 测试仅英文模式
    auto enOnly = SplitOptions.englishOnly();
    sentences = splitSentencesPure(text, enOnly);
    
    writeln("仅英文模式输出: ");
    foreach (i, sentence; sentences) {
        writeln("  [", i, "]: ", sentence);
    }
    
    assert(sentences.length == 1);
    assert(sentences[0] == "中文句子。English sentence!");
    
    writeln("✓ 通过");
}
