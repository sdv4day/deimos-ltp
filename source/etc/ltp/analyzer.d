/**
 * LTP 分析器模块
 * 提供中文自然语言处理功能，包括分词、词性标注和命名实体识别
 */
module etc.ltp.analyzer;

import std.stdio;
import std.string;
import std.json;
import std.array;
import std.file;
import deimos.ltp.cffi;
import etc.ltp.iface;
import std.logger;

/**
 * 回调数据收集器
 */
struct CallbackData {
    string[] results;
    
    static extern (C) void handler(void* state, const(ubyte)* tag, size_t tag_len, 
                                   size_t tag_index, size_t tag_total) {
        auto data = cast(CallbackData*)state;
        if (data && tag && tag_len > 0) {
            char[] chars = new char[tag_len];
            for (size_t i = 0; i < tag_len; i++) {
                chars[i] = cast(char)tag[i];
            }
            data.results ~= idup(chars);
        }
    }
    
    static extern (C) void batchHandler(void* state, const(ubyte)* tag, size_t tag_len, 
                                        size_t tag_index, size_t tag_total,
                                        size_t batch_index, size_t batch_total) {
        auto data = cast(CallbackData*)state;
        if (data && tag && tag_len > 0) {
            char[] chars = new char[tag_len];
            for (size_t i = 0; i < tag_len; i++) {
                chars[i] = cast(char)tag[i];
            }
            data.results ~= idup(chars);
        }
    }
}

/**
 * 分词结果结构
 */
struct CWSResult {
    string text;           // 原始文本
    string[] words;        // 分词结果
    
    this(string text, string[] words) {
        this.text = text;
        this.words = words;
    }
    
    JSONValue toJSON() {
        JSONValue[] wordsArray;
        foreach (word; words) {
            wordsArray ~= JSONValue(word);
        }
        
        JSONValue obj;
        obj["text"] = JSONValue(text);
        obj["words"] = JSONValue(wordsArray);
        return obj;
    }
}

/**
 * 词性标注结果结构
 */
struct POSResult {
    string[] words;        // 词语
    string[] pos;          // 词性
    
    this(string[] words, string[] pos) {
        this.words = words;
        this.pos = pos;
    }
    
    JSONValue toJSON() {
        JSONValue[] resultArray;
        for (size_t i = 0; i < words.length && i < pos.length; i++) {
            JSONValue item;
            item["word"] = JSONValue(words[i]);
            item["pos"] = JSONValue(pos[i]);
            resultArray ~= item;
        }
        
        JSONValue obj;
        obj["tags"] = JSONValue(resultArray);
        return obj;
    }
}

/**
 * 命名实体识别结果结构
 */
struct NERResult {
    string[] words;        // 词语
    string[] entities;     // 实体标签
    
    this(string[] words, string[] entities) {
        this.words = words;
        this.entities = entities;
    }
    
    JSONValue toJSON() {
        JSONValue[] resultArray;
        for (size_t i = 0; i < words.length && i < entities.length; i++) {
            JSONValue item;
            item["word"] = JSONValue(words[i]);
            item["entity"] = JSONValue(entities[i]);
            resultArray ~= item;
        }
        
        JSONValue obj;
        obj["entities"] = JSONValue(resultArray);
        return obj;
    }
}

/**
 * 完整的分析结果
 */
struct AnalysisResult {
    string input;                      // 输入文本
    CWSResult cws;                     // 分词结果
    POSResult pos;                     // 词性标注结果
    NERResult ner;                     // 命名实体识别结果
    
    JSONValue toJSON() {
        JSONValue obj;
        obj["input"] = JSONValue(input);
        obj["cws"] = cws.toJSON();
        obj["pos"] = pos.toJSON();
        obj["ner"] = ner.toJSON();
        return obj;
    }
}

/**
 * LTP 分析器配置结构
 * 用于指定要加载的模型类型
 */
struct LTPConfig {
    bool enableCWS;   ///< 是否启用分词模型
    bool enablePOS;   ///< 是否启用词性标注模型
    bool enableNER;   ///< 是否启用命名实体识别模型
    
    /**
     * 静态工厂方法 - 创建默认配置（启用所有模型）
     * 
     * 返回：
     *   LTPConfig - 所有模型都启用的配置
     */
    static LTPConfig allEnabled() {
        LTPConfig config;
        config.enableCWS = true;
        config.enablePOS = true;
        config.enableNER = true;
        return config;
    }
    
    /**
     * 静态工厂方法 - 创建仅分词配置
     * 
     * 返回：
     *   LTPConfig - 仅启用分词模型的配置
     */
    static LTPConfig cwsOnly() {
        LTPConfig config;
        config.enableCWS = true;
        config.enablePOS = false;
        config.enableNER = false;
        return config;
    }
    
    /**
     * 静态工厂方法 - 创建分词+词性配置
     * 
     * 返回：
     *   LTPConfig - 启用分词和词性标注的配置
     */
    static LTPConfig cwsAndPos() {
        LTPConfig config;
        config.enableCWS = true;
        config.enablePOS = true;
        config.enableNER = false;
        return config;
    }
}

/**
 * LTP 分析器类
 * 
 * 提供中文自然语言处理功能，支持分词(CWS)、词性标注(POS)和命名实体识别(NER)
 * 实现 ILTPAnalyzer 统一接口
 * 
 * 线程安全性说明：
 * - Model* 指针本身是线程安全的（Rust 实现保证）
 * - 但多个线程同时调用 analyze() 时，每个线程需要独立的 CallbackData
 * - 建议：多线程环境下，每个线程创建独立的 LTPAnalyzer 实例，或使用同步机制
 * 
 * 使用示例：
 * ```d
 * import etc.ltp.interface;  // 导入统一接口
 * 
 * // 使用统一接口
 * ILTPAnalyzer analyzer = new LTPAnalyzer("model");
 * auto result = analyzer.analyze("我爱北京");
 * writeln(result.words.length);
 * 
 * // 或直接使用具体类
 * auto localAnalyzer = new LTPAnalyzer("model");
 * auto localResult = localAnalyzer.analyze("我爱北京");
 * ```
 */
class LTPAnalyzer : ILTPAnalyzer {
private:
    Model* cwsModel;      ///< 分词模型指针
    Model* posModel;      ///< 词性标注模型指针
    Model* nerModel;      ///< 命名实体识别模型指针
    LTPConfig config;     ///< 模型配置
    
public:
    /**
     * 构造函数 - 加载指定的模型
     * 
     * 参数：
     *   modelDir: 模型文件所在目录路径（默认: "model"）
     *   config: 模型配置，指定要加载哪些模型（默认: 加载所有模型）
     * 
     * 说明：
     *   - 根据 config 配置选择性加载模型，避免不必要的加载时间
     *   - 如果模型文件不存在，对应的指针将为 null
     *   - NER 模型依赖 POS 结果，POS 依赖 CWS 结果
     * 
     * 示例：
     * ```d
     * // 加载所有模型
     * auto analyzer = new LTPAnalyzer("model");
     * 
     * // 只加载分词模型（快速启动）
     * auto fastAnalyzer = new LTPAnalyzer("model", LTPConfig.cwsOnly());
     * ```
     */
    this(string modelDir = "model", LTPConfig config = LTPConfig.allEnabled()) {
        this.config = config;
        
        // 根据配置加载分词模型
        if (config.enableCWS) {
            string cwsPath = modelDir ~ "/cws_model.bin";
            if (std.file.exists(cwsPath)) {
                auto pathBytes = cast(const(ubyte)*)cwsPath.ptr;
                cwsModel = model_load(pathBytes);
            }else{ 
                warning("CWS model not found: ", cwsPath);
            }
        }
        
        // 根据配置加载词性标注模型
        if (config.enablePOS) {
            string posPath = modelDir ~ "/pos_model.bin";
            if (std.file.exists(posPath)) {
                auto pathBytes = cast(const(ubyte)*)posPath.ptr;
                posModel = model_load(pathBytes);
            }else {
                warning("POS model not found: ", posPath);
            }
        }
        
        // 根据配置加载命名实体识别模型
        if (config.enableNER) {
            string nerPath = modelDir ~ "/ner_model.bin";
            if (std.file.exists(nerPath)) {
                auto pathBytes = cast(const(ubyte)*)nerPath.ptr;
                nerModel = model_load(pathBytes);
            }else {
                warning("NER model not found: ", nerPath);
            }
        }
    }
    
    /**
     * 析构函数 - 释放所有模型资源
     * 
     * 说明：
     *   - 自动释放已加载的模型内存
     *   - 将模型指针设置为 null，避免悬空指针
     */
    ~this() {
        if (cwsModel) model_release(&cwsModel);
        if (posModel) model_release(&posModel);
        if (nerModel) model_release(&nerModel);
    }
    
    /**
     * 对单个句子进行完整分析
     * 
     * 参数：
     *   sentence: 待分析的中文句子
     * 
     * 返回：
     *   AnalysisResult - 包含分词、词性标注、命名实体识别的完整结果
     * 
     * 说明：
     *   - 按顺序执行：CWS → POS → NER
     *   - 如果某个模型未加载，对应的结果将为空
     *   - POS 需要 CWS 的结果，NER 需要 CWS 和 POS 的结果
     *   - 此方法不是线程安全的，多线程调用需加锁或使用独立实例
     * 
     * 示例：
     * ```d
     * auto result = analyzer.analyze("我爱北京天安门");
     * writeln(result.cws.words);    // ["我", "爱", "北京", "天安门"]
     * writeln(result.pos.pos);      // ["r", "v", "ns", "ns"]
     * writeln(result.ner.entities); // ["O", "O", "B-Ns", "E-Ns"]
     * ```
     */
    AnalysisResult analyzeLocal(string sentence) {
        AnalysisResult result;
        result.input = sentence;
        
        // 1. 中文分词
        if (cwsModel) {
            auto sentenceBytes = cast(const(ubyte)*)sentence.ptr;
            CallbackData cwsData;
            Callback cwsCallback;
            cwsCallback.state = &cwsData;
            cwsCallback.call = cast(CallbackFunc)&CallbackData.handler;
            
            model_cws_predict(cwsModel, sentenceBytes, sentence.length, cwsCallback);
            result.cws = CWSResult(sentence, cwsData.results);
        }
        
        // 2. 词性标注（需要分词结果）
        if (posModel && result.cws.words.length > 0) {
            auto wordPtrs = new ubyte*[result.cws.words.length];
            auto wordLens = new size_t[result.cws.words.length];
            
            for (size_t i = 0; i < result.cws.words.length; i++) {
                wordPtrs[i] = cast(ubyte*)result.cws.words[i].ptr;
                wordLens[i] = result.cws.words[i].length;
            }
            
            CallbackData posData;
            Callback posCallback;
            posCallback.state = &posData;
            posCallback.call = cast(CallbackFunc)&CallbackData.handler;
            
            model_pos_predict(posModel, cast(const(ubyte*)*)wordPtrs.ptr, 
                            wordLens.ptr, result.cws.words.length, posCallback);
            
            result.pos = POSResult(result.cws.words, posData.results);
        }
        
        // 3. 命名实体识别（需要分词和词性结果）
        if (nerModel && result.pos.words.length > 0 && result.pos.pos.length > 0) {
            auto wordPtrs = new ubyte*[result.pos.words.length];
            auto wordLens = new size_t[result.pos.words.length];
            auto posPtrs = new ubyte*[result.pos.pos.length];
            auto posLens = new size_t[result.pos.pos.length];
            
            for (size_t i = 0; i < result.pos.words.length; i++) {
                wordPtrs[i] = cast(ubyte*)result.pos.words[i].ptr;
                wordLens[i] = result.pos.words[i].length;
                posPtrs[i] = cast(ubyte*)result.pos.pos[i].ptr;
                posLens[i] = result.pos.pos[i].length;
            }
            
            CallbackData nerData;
            Callback nerCallback;
            nerCallback.state = &nerData;
            nerCallback.call = cast(CallbackFunc)&CallbackData.handler;
            
            model_ner_predict(nerModel, 
                            cast(const(ubyte*)*)wordPtrs.ptr, wordLens.ptr,
                            cast(const(ubyte*)*)posPtrs.ptr, posLens.ptr,
                            result.pos.words.length, nerCallback);
            
            result.ner = NERResult(result.pos.words, nerData.results);
        }
        
        return result;
    }
    
    /**
     * 批量分析多个句子
     * 
     * 参数：
     *   sentences: 待分析的句子数组
     * 
     * 返回：
     *   AnalysisResult[] - 每个句子对应的分析结果数组
     * 
     * 说明：
     *   - 自动过滤空字符串
     *   - 按顺序逐个分析，不是并行处理
     *   - 如需高性能批量处理，建议使用底层的 batch_predict API
     *   - 此方法不是线程安全的
     * 
     * 示例：
     * ```d
     * string[] texts = ["第一句", "第二句", "第三句"];
     * auto results = analyzer.analyzeBatchLocal(texts);
     * writeln(results.length); // 3
     * ```
     */
    AnalysisResult[] analyzeBatchLocal(string[] sentences) {
        AnalysisResult[] results;
        foreach (sentence; sentences) {
            if (sentence.length > 0) {
                results ~= analyzeLocal(sentence);
            }
        }
        return results;
    }
    
    // ==================== ILTPAnalyzer 接口实现 ====================
    
    /**
     * 实现 ILTPAnalyzer.analyze 方法
     * 
     * 将本地的 AnalysisResult 转换为统一的 UnifiedAnalysisResult
     */
    override UnifiedAnalysisResult analyze(string sentence) {
        // 调用原有的分析方法
        AnalysisResult localResult = this.analyzeLocal(sentence);
        
        // 转换为统一格式
        UnifiedAnalysisResult unified;
        unified.text = localResult.input;
        
        // 转换分词结果
        size_t wordCount = localResult.cws.words.length;
        for (size_t i = 0; i < wordCount; i++) {
            UnifiedWord word;
            word.text = localResult.cws.words[i];
            
            // 如果有 POS 结果，添加词性
            if (i < localResult.pos.pos.length) {
                word.pos = localResult.pos.pos[i];
            }
            
            // 如果有 NER 结果，添加实体标签
            if (i < localResult.ner.entities.length) {
                word.entity = localResult.ner.entities[i];
            }
            
            unified.words ~= word;
        }
        
        // 转换命名实体（从 NER 结果中提取）
        // 注意：本地 NER 是 BIO 标注，需要提取完整的实体
        extractNamedEntities(localResult, unified);
        
        return unified;
    }
    
    /**
     * 实现 ILTPAnalyzer.analyzeBatch 方法
     */
    override UnifiedAnalysisResult[] analyzeBatch(string[] sentences) {
        UnifiedAnalysisResult[] results;
        foreach (sentence; sentences) {
            if (sentence.length > 0) {
                // 调用接口方法（会内部调用 analyzeLocal）
                results ~= this.analyze(sentence);
            }
        }
        return results;
    }
    
    /**
     * 实现 ILTPAnalyzer.analyzerType 方法
     */
    override string analyzerType() {
        return "local";
    }
    
private:
    /**
     * 从本地 NER 结果中提取命名实体
     * 
     * 参数：
     *   localResult: 本地分析结果
     *   unified: 统一结果（输出）
     */
    void extractNamedEntities(AnalysisResult localResult, ref UnifiedAnalysisResult unified) {
        if (localResult.ner.entities.length == 0) {
            return;
        }
        
        string currentEntityText;
        string currentEntityType;
        int currentOffset = 0;
        bool inEntity = false;
        
        for (size_t i = 0; i < localResult.ner.entities.length; i++) {
            string tag = localResult.ner.entities[i];
            string word = localResult.cws.words[i];
            
            if (tag.startsWith("B-")) {
                // 开始新实体
                if (inEntity && currentEntityText.length > 0) {
                    // 保存前一个实体
                    UnifiedNamedEntity ne;
                    ne.text = currentEntityText;
                    ne.type = currentEntityType;
                    ne.offset = currentOffset;
                    ne.length = cast(int)currentEntityText.length;
                    unified.entities ~= ne;
                }
                
                // 开始新实体
                currentEntityType = tag[2..$];  // 去掉 "B-" 前缀
                currentEntityText = word;
                currentOffset = getWordOffset(localResult.cws.words, i);
                inEntity = true;
            } else if (tag.startsWith("S-")) {
                // 单字实体（Single）
                // 先保存前一个实体（如果有）
                if (inEntity && currentEntityText.length > 0) {
                    UnifiedNamedEntity ne;
                    ne.text = currentEntityText;
                    ne.type = currentEntityType;
                    ne.offset = currentOffset;
                    ne.length = cast(int)currentEntityText.length;
                    unified.entities ~= ne;
                    inEntity = false;
                    currentEntityText = "";
                }
                
                // 添加单字实体
                UnifiedNamedEntity ne;
                ne.text = word;
                ne.type = tag[2..$];  // 去掉 "S-" 前缀
                ne.offset = getWordOffset(localResult.cws.words, i);
                ne.length = cast(int)word.length;
                unified.entities ~= ne;
            } else if (tag.startsWith("I-") || tag.startsWith("E-")) {
                // 继续实体
                if (inEntity) {
                    currentEntityText ~= word;
                }
            } else if (tag == "O") {
                // 非实体，结束当前实体
                if (inEntity && currentEntityText.length > 0) {
                    UnifiedNamedEntity ne;
                    ne.text = currentEntityText;
                    ne.type = currentEntityType;
                    ne.offset = currentOffset;
                    ne.length = cast(int)currentEntityText.length;
                    unified.entities ~= ne;
                    inEntity = false;
                    currentEntityText = "";
                }
            }
        }
        
        // 处理最后一个实体
        if (inEntity && currentEntityText.length > 0) {
            UnifiedNamedEntity ne;
            ne.text = currentEntityText;
            ne.type = currentEntityType;
            ne.offset = currentOffset;
            ne.length = cast(int)currentEntityText.length;
            unified.entities ~= ne;
        }
    }
    
    /**
     * 计算第 index 个词在原文中的偏移量
     */
    int getWordOffset(string[] words, size_t index) {
        int offset = 0;
        for (size_t i = 0; i < index; i++) {
            offset += words[i].length;
        }
        return offset;
    }
}

/**
 * 将分析结果转换为 JSON 字符串
 * 
 * 参数：
 *   results: 分析结果数组
 * 
 * 返回：
 *   string - JSON 格式的字符串，包含 count 和 results 字段
 * 
 * JSON 格式示例：
 * ```json
 * {
 *   "count": 1,
 *   "results": [
 *     {
 *       "input": "我爱北京",
 *       "cws": {"text": "我爱北京", "words": ["我", "爱", "北京"]},
 *       "pos": {"tags": [{"word": "我", "pos": "r"}, ...]},
 *       "ner": {"entities": [{"word": "我", "entity": "O"}, ...]}
 *     }
 *   ]
 * }
 * ```
 */
string resultsToJSON(AnalysisResult[] results) {
    JSONValue[] resultArray;
    foreach (result; results) {
        resultArray ~= result.toJSON();
    }
    
    JSONValue root;
    root["results"] = JSONValue(resultArray);
    root["count"] = JSONValue(cast(long)results.length);
    
    // 使用默认的 JSON 序列化
    return root.toString();
}
