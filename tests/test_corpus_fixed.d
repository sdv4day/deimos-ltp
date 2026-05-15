/**
 * 修复版本的测试语料验证程序
 * 修复UTF-8编码和字符处理问题
 */
import std.stdio;
import std.string;
import std.algorithm;
import std.algorithm.searching;
import std.file;
import std.datetime;
import std.format;
import std.utf;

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
    
    static SplitOptions chineseOnly() {
        SplitOptions opts;
        opts.useZh = true;
        opts.useEn = false;
        opts.bracketAsEntity = true;
        opts.zhQuoteAsEntity = true;
        opts.enQuoteAsEntity = false;
        return opts;
    }
    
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
 * 修复版本：正确处理UTF-8字符和字节索引
 */
string[] splitSentencesPure(string text, SplitOptions options = SplitOptions.defaultOptions()) {
    if (text.length == 0) {
        return [];
    }
    
    string[] result;
    size_t byteStart = 0;  // 字节索引开始位置
    
    // 跟踪成对符号的状态
    int zhQuoteLevel = 0;
    int enQuoteLevel = 0;
    int bracketLevel = 0;
    
    // 使用字节索引遍历，正确处理UTF-8
    size_t bytePos = 0;
    while (bytePos < text.length) {
        dchar c;
        size_t charLen;
        
        // 安全解码UTF-8字符
        try {
            size_t tempPos = bytePos;
            c = text.decode(tempPos);
            charLen = tempPos - bytePos;
        } catch (Exception e) {
            // 跳过无效字符
            bytePos++;
            continue;
        }
        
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
            if (bytePos + charLen < text.length) {
                dchar next;
                size_t nextLen;
                try {
                    size_t tempPos = bytePos + charLen;
                    next = text.decode(tempPos);
                    nextLen = tempPos - (bytePos + charLen);
                    if ((c == '.' && next == '.') || (c == '。' && next == '。')) {
                        isSpecialCase = true;
                        // 跳过省略号的其余部分
                        size_t j = bytePos + charLen;
                        while (j < text.length) {
                            dchar checkChar;
                            size_t checkLen;
                            try {
                                size_t checkPos = j;
                                checkChar = text.decode(checkPos);
                                checkLen = checkPos - j;
                                if (checkChar == c || (c == '.' && checkChar == '.')) {
                                    j += checkLen;
                                } else {
                                    break;
                                }
                            } catch (Exception e) {
                                break;
                            }
                        }
                        bytePos = j - charLen; // 调整到省略号最后一个字符
                    }
                } catch (Exception e) {
                    // 忽略解码错误
                }
            }
            
            // 检查小数点（数字.数字）
            if (c == '.' && bytePos > 0 && bytePos + charLen < text.length) {
                try {
                    // 获取前一个字符
                    size_t prevPos = bytePos - 1;
                    while (prevPos > 0 && (text[prevPos] & 0xC0) == 0x80) {
                        prevPos--; // 跳过UTF-8续字节
                    }
                    size_t tempPrevPos = prevPos;
                    dchar prev = text.decode(tempPrevPos);
                    
                    // 获取后一个字符
                    size_t nextPos = bytePos + charLen;
                    dchar next = text.decode(nextPos);
                    
                    if (prev >= '0' && prev <= '9' && next >= '0' && next <= '9') {
                        isSpecialCase = true;
                    }
                } catch (Exception e) {
                    // 忽略解码错误
                }
            }
            
            if (!isSpecialCase) {
                // 提取句子（使用字节索引）
                string sentence = text[byteStart..bytePos + charLen];
                sentence = sentence.strip();
                
                if (sentence.length > 0) {
                    result ~= sentence;
                }
                byteStart = bytePos + charLen;
            }
        }
        
        bytePos += charLen;
    }
    
    // 处理最后一段
    if (byteStart < text.length) {
        string lastSentence = text[byteStart..$].strip();
        if (lastSentence.length > 0) {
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
    
    writeln("=== 修复版本测试语料验证 splitSentencesPure 函数 ===");
    
    // 读取测试语料文件
    string corpusFile = "test_corpus_5000_full.txt";
    string corpusText;
    
    try {
        corpusText = readText(corpusFile);
        writeln("成功读取测试语料文件: ", corpusFile);
        writeln("文件大小: ", corpusText.length, " 字符");
        writeln("行数: ", corpusText.count('\n') + 1);
    } catch (Exception e) {
        writeln("读取文件失败: ", e.msg);
        return;
    }
    
    writeln("\n--- 测试修复版 splitSentencesPure 函数 ---");
    
    // 测试修复版纯 D 实现
    auto startTime = Clock.currTime();
    auto pureSentences = splitSentencesPure(corpusText);
    auto endTime = Clock.currTime();
    auto pureDuration = endTime - startTime;
    
    writeln("修复版纯 D 实现结果:");
    writeln("  句子数量: ", pureSentences.length);
    writeln("  处理时间: ", pureDuration.total!"msecs", " 毫秒");
    
    // 显示前 10 个句子作为示例
    writeln("\n前 10 个句子:");
    foreach (i, sentence; pureSentences[0..min(10, $)]) {
        writeln("  [", i, "]: ", sentence);
    }
    
    // 测试不同配置选项
    writeln("\n--- 测试不同配置选项 ---");
    
    // 仅中文模式
    auto zhOnly = SplitOptions.chineseOnly();
    auto zhSentences = splitSentencesPure(corpusText, zhOnly);
    writeln("仅中文模式句子数: ", zhSentences.length);
    
    // 仅英文模式
    auto enOnly = SplitOptions.englishOnly();
    auto enSentences = splitSentencesPure(corpusText, enOnly);
    writeln("仅英文模式句子数: ", enSentences.length);
    
    // 统计分析
    writeln("\n--- 统计分析 ---");
    analyzeSentences(pureSentences);
    
    // 保存结果到文件
    saveResults(pureSentences, "fixed_sentences_output.txt");
    
    writeln("\n=== 测试完成 ===");
}

void analyzeSentences(string[] sentences) {
    if (sentences.length == 0) return;
    
    size_t totalLength = 0;
    size_t minLength = size_t.max;
    size_t maxLength = 0;
    size_t[10] lengthHistogram; // 0-9, 10-19, 20-29, ... 90+
    
    foreach (sentence; sentences) {
        totalLength += sentence.length;
        minLength = min(minLength, sentence.length);
        maxLength = max(maxLength, sentence.length);
        
        // 长度分布统计
        size_t bucket = min(9, sentence.length / 10);
        lengthHistogram[bucket]++;
    }
    
    double avgLength = cast(double)totalLength / sentences.length;
    
    writeln("句子统计:");
    writeln("  总句数: ", sentences.length);
    writeln("  平均长度: ", format("%.2f", avgLength), " 字符");
    writeln("  最短句子: ", minLength, " 字符");
    writeln("  最长句子: ", maxLength, " 字符");
    
    writeln("  长度分布:");
    foreach (i, count; lengthHistogram) {
        if (count > 0) {
            size_t start = i * 10;
            size_t end = (i == 9) ? maxLength : (i + 1) * 10 - 1;
            writeln("    ", start, "-", end, " 字符: ", count, " 句");
        }
    }
    
    // 统计标点符号
    size_t zhPeriods = 0, zhExclamations = 0, zhQuestions = 0, zhSemicolons = 0;
    size_t enPeriods = 0, enExclamations = 0, enQuestions = 0, enSemicolons = 0;
    
    foreach (sentence; sentences) {
        foreach (dchar c; sentence) {
            switch (c) {
                case '。': zhPeriods++; break;
                case '！': zhExclamations++; break;
                case '？': zhQuestions++; break;
                case '；': zhSemicolons++; break;
                case '.': enPeriods++; break;
                case '!': enExclamations++; break;
                case '?': enQuestions++; break;
                case ';': enSemicolons++; break;
                default: break;
            }
        }
    }
    
    writeln("  标点符号统计:");
    writeln("    中文句号(。): ", zhPeriods);
    writeln("    中文感叹号(！): ", zhExclamations);
    writeln("    中文问号(？): ", zhQuestions);
    writeln("    中文分号(；): ", zhSemicolons);
    writeln("    英文句号(.): ", enPeriods);
    writeln("    英文感叹号(!): ", enExclamations);
    writeln("    英文问号(?): ", enQuestions);
    writeln("    英文分号(;): ", enSemicolons);
}

void saveResults(string[] sentences, string filename) {
    try {
        File output = File(filename, "w");
        
        output.writeln("=== 修复版 splitSentencesPure 函数输出结果 ===");
        output.writeln("总句子数: ", sentences.length);
        output.writeln("生成时间: ", Clock.currTime());
        output.writeln("\n=== 句子列表 ===\n");
        
        foreach (i, sentence; sentences) {
            output.writeln("句子 ", i + 1, ": ", sentence);
            output.writeln();
        }
        
        output.close();
        writeln("结果已保存到: ", filename);
    } catch (Exception e) {
        writeln("保存结果失败: ", e.msg);
    }
}
