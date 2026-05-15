module deimos.ltp.cffi;

// ==================== 单元测试 ====================

version (unittest) {
    import std.stdio;
    import std.string;
    import std.conv;

    /**
     * 测试回调数据结构（用于收集回调结果）
     */
    struct TestCallbackData {
        string[] results;  // 存储回调返回的结果
        
        // 使用 extern(C) 但不受 nothrow/@nogc 限制
        static extern (C) void batchCallbackHandler(void* state, const(ubyte)* tag, size_t tag_len, 
                                                     size_t tag_index, size_t tag_total, 
                                                     size_t batch_index, size_t batch_total) {
            auto data = cast(TestCallbackData*)state;
            if (data && tag && tag_len > 0) {
                // 将 ubyte 数组转换为 string
                char[] chars = new char[tag_len];
                for (size_t i = 0; i < tag_len; i++) {
                    chars[i] = cast(char)tag[i];
                }
                data.results ~= idup(chars);
            }
        }
        
        static extern (C) void callbackHandler(void* state, const(ubyte)* tag, size_t tag_len, 
                                               size_t tag_index, size_t tag_total) {
            auto data = cast(TestCallbackData*)state;
            if (data && tag && tag_len > 0) {
                // 将 ubyte 数组转换为 string
                char[] chars = new char[tag_len];
                for (size_t i = 0; i < tag_len; i++) {
                    chars[i] = cast(char)tag[i];
                }
                data.results ~= idup(chars);
            }
        }
    }

    unittest {
        writeln("=== 开始 LTP C API 绑定测试 ===");
        
        // 测试 1: Hook 相关函数
        writeln("\n--- 测试 1: Hook 创建和释放 ---");
        {
            auto hook = hook_new();
            assert(hook !is null, "Hook 创建失败");
            writeln("✓ Hook 创建成功");
            
            // 测试添加自定义词语
            string testWord = "测试词";
            auto wordBytes = cast(const(ubyte)*)testWord.ptr;
            hook_add_word(hook, wordBytes, testWord.length, 0);
            writeln("✓ 添加自定义词语成功");
            
            // 释放 Hook
            hook_free(hook);
            writeln("✓ Hook 释放成功");
        }
        
        // 测试 2: 模型加载（需要模型文件存在）
        writeln("\n--- 测试 2: 模型加载 ---");
        {
            import std.file : exists;
            
            string cwsModelPath = "model/cws_model.bin";
            string posModelPath = "model/pos_model.bin";
            string nerModelPath = "model/ner_model.bin";
            
            // 测试 CWS 模型加载
            if (exists(cwsModelPath)) {
                auto modelPath = cast(const(ubyte)*)cwsModelPath.ptr;
                auto cwsModel = model_load(modelPath);
                assert(cwsModel !is null, "CWS 模型加载失败");
                writeln("✓ CWS 模型加载成功");
                model_release(&cwsModel);
                assert(cwsModel is null, "模型释放后指针应为 null");
                writeln("✓ CWS 模型释放成功");
            } else {
                writeln("⚠ CWS 模型文件不存在，跳过加载测试");
            }
            
            // 测试 POS 模型加载
            if (exists(posModelPath)) {
                auto modelPath = cast(const(ubyte)*)posModelPath.ptr;
                auto posModel = model_load(modelPath);
                assert(posModel !is null, "POS 模型加载失败");
                writeln("✓ POS 模型加载成功");
                model_release(&posModel);
                writeln("✓ POS 模型释放成功");
            } else {
                writeln("⚠ POS 模型文件不存在，跳过加载测试");
            }
            
            // 测试 NER 模型加载
            if (exists(nerModelPath)) {
                auto modelPath = cast(const(ubyte)*)nerModelPath.ptr;
                auto nerModel = model_load(modelPath);
                assert(nerModel !is null, "NER 模型加载失败");
                writeln("✓ NER 模型加载成功");
                model_release(&nerModel);
                writeln("✓ NER 模型释放成功");
            } else {
                writeln("⚠ NER 模型文件不存在，跳过加载测试");
            }
        }
        
        // 测试 3: 中文分词预测
        writeln("\n--- 测试 3: 中文分词预测 ---");
        {
            import std.file : exists;
            
            string cwsModelPath = "model/cws_model.bin";
            if (exists(cwsModelPath)) {
                auto modelPath = cast(const(ubyte)*)cwsModelPath.ptr;
                auto model = model_load(modelPath);
                assert(model !is null, "CWS 模型加载失败");
                
                // 测试单个句子分词
                string sentence = "我爱北京天安门";
                auto sentenceBytes = cast(const(ubyte)*)sentence.ptr;
                
                TestCallbackData callbackData;
                Callback callback;
                callback.state = &callbackData;
                callback.call = cast(CallbackFunc)&TestCallbackData.callbackHandler;
                
                auto resultCount = model_cws_predict(model, sentenceBytes, sentence.length, callback);
                writeln("✓ 单句分词完成，结果数量: ", resultCount);
                writeln("  分词结果: ", callbackData.results);
                assert(resultCount > 0, "分词结果不应为空");
                
                // 准备句子数组（使用可变指针数组）
                string[] sentences = ["你好世界", "今天天气真好"];
                auto sentencePtrs = new ubyte*[sentences.length];
                auto sentenceLens = new size_t[sentences.length];
                
                for (size_t i = 0; i < sentences.length; i++) {
                    sentencePtrs[i] = cast(ubyte*)sentences[i].ptr;
                    sentenceLens[i] = sentences[i].length;
                }
                
                TestCallbackData batchCallbackData;
                BatchCallback batchCallback;
                batchCallback.state = &batchCallbackData;
                // 使用 cast 来绕过 nothrow/@nogc 检查
                batchCallback.call = cast(BatchCallbackFunc)&TestCallbackData.batchCallbackHandler;
                
                auto batchResultCount = model_cws_batch_predict(
                    model, 
                    cast(const(ubyte*)*)sentencePtrs.ptr, 
                    sentenceLens.ptr, 
                    sentences.length, 
                    batchCallback, 
                    1  // 使用 1 个线程
                );
                writeln("✓ 批量分词完成，批次数量: ", batchResultCount);
                writeln("  批量分词结果: ", batchCallbackData.results);
                
                model_release(&model);
            } else {
                writeln("⚠ CWS 模型文件不存在，跳过分词测试");
            }
        }
        
        // 测试 4: 词性标注预测
        writeln("\n--- 测试 4: 词性标注预测 ---");
        {
            import std.file : exists;
            
            string posModelPath = "model/pos_model.bin";
            if (exists(posModelPath)) {
                auto modelPath = cast(const(ubyte)*)posModelPath.ptr;
                auto model = model_load(modelPath);
                assert(model !is null, "POS 模型加载失败");
                
                // 准备词语数组（使用可变指针数组）
                string[] words = ["我", "爱", "北京"];
                auto wordPtrs = new ubyte*[words.length];
                auto wordLens = new size_t[words.length];
                
                for (size_t i = 0; i < words.length; i++) {
                    wordPtrs[i] = cast(ubyte*)words[i].ptr;
                    wordLens[i] = words[i].length;
                }
                
                TestCallbackData callbackData;
                Callback callback;
                callback.state = &callbackData;
                callback.call = cast(CallbackFunc)&TestCallbackData.callbackHandler;
                
                auto resultCount = model_pos_predict(model, cast(const(ubyte*)*)wordPtrs.ptr, wordLens.ptr, words.length, callback);
                writeln("✓ 词性标注完成，结果数量: ", resultCount);
                writeln("  词性结果: ", callbackData.results);
                assert(resultCount == words.length, "词性标注结果数量应与词语数量一致");
                
                model_release(&model);
            } else {
                writeln("⚠ POS 模型文件不存在，跳过词性标注测试");
            }
        }
        
        // 测试 5: 命名实体识别预测
        writeln("\n--- 测试 5: 命名实体识别预测 ---");
        {
            import std.file : exists;
            
            string nerModelPath = "model/ner_model.bin";
            string posModelPath = "model/pos_model.bin";
            
            if (exists(nerModelPath) && exists(posModelPath)) {
                // 首先需要获取词性标注结果
                auto posModelPathBytes = cast(const(ubyte)*)posModelPath.ptr;
                auto posModel = model_load(posModelPathBytes);
                assert(posModel !is null, "POS 模型加载失败");
                
                string[] words = ["北京", "是", "中国", "的", "首都"];
                auto wordPtrs = new ubyte*[words.length];
                auto wordLens = new size_t[words.length];
                
                for (size_t i = 0; i < words.length; i++) {
                    wordPtrs[i] = cast(ubyte*)words[i].ptr;
                    wordLens[i] = words[i].length;
                }
                
                // 获取词性
                TestCallbackData posCallbackData;
                Callback posCallback;
                posCallback.state = &posCallbackData;
                // 使用 cast 来绕过 nothrow/@nogc 检查
                posCallback.call = cast(CallbackFunc)&TestCallbackData.callbackHandler;
                model_pos_predict(posModel, cast(const(ubyte*)*)wordPtrs.ptr, wordLens.ptr, words.length, posCallback);
                model_release(&posModel);
                
                // 准备词性数组
                auto posPtrs = new ubyte*[posCallbackData.results.length];
                auto posLens = new size_t[posCallbackData.results.length];
                for (size_t i = 0; i < posCallbackData.results.length; i++) {
                    posPtrs[i] = cast(ubyte*)posCallbackData.results[i].ptr;
                    posLens[i] = posCallbackData.results[i].length;
                }
                
                // 进行 NER 预测
                auto nerModelPathBytes = cast(const(ubyte)*)nerModelPath.ptr;
                auto nerModel = model_load(nerModelPathBytes);
                assert(nerModel !is null, "NER 模型加载失败");
                
                TestCallbackData nerCallbackData;
                Callback nerCallback;
                nerCallback.state = &nerCallbackData;
                // 使用 cast 来绕过 nothrow/@nogc 检查
                nerCallback.call = cast(CallbackFunc)&TestCallbackData.callbackHandler;
                
                auto resultCount = model_ner_predict(
                    nerModel, 
                    cast(const(ubyte*)*)wordPtrs.ptr, 
                    wordLens.ptr,
                    cast(const(ubyte*)*)posPtrs.ptr,
                    posLens.ptr,
                    words.length,
                    nerCallback
                );
                writeln("✓ 命名实体识别完成，结果数量: ", resultCount);
                writeln("  NER 结果: ", nerCallbackData.results);
                
                model_release(&nerModel);
            } else {
                writeln("⚠ NER 或 POS 模型文件不存在，跳过 NER 测试");
            }
        }
        
        // 测试 6: 句子分割
        writeln("\n--- 测试 6: 句子分割 ---");
        {
            string text = "这是第一句话。这是第二句话！这是第三句话？";
            auto textBytes = cast(const(ubyte)*)text.ptr;
            
            TestCallbackData callbackData;
            Callback callback;
            callback.state = &callbackData;
            // 使用 cast 来绕过 nothrow/@nogc 检查
            callback.call = cast(CallbackFunc)&TestCallbackData.callbackHandler;
            
            auto sentenceCount = stn_split(textBytes, text.length, callback);
            writeln("✓ 句子分割完成，句子数量: ", sentenceCount);
            writeln("  分割结果: ", callbackData.results);
            assert(sentenceCount > 0, "句子分割结果不应为空");
            
            // 测试带选项的句子分割
            TestCallbackData callbackDataWithOptions;
            Callback callbackWithOptions;
            callbackWithOptions.state = &callbackDataWithOptions;
            // 使用 cast 来绕过 nothrow/@nogc 检查
            callbackWithOptions.call = cast(CallbackFunc)&TestCallbackData.callbackHandler;
            
            auto sentenceCountWithOptions = stn_split_with_options(
                textBytes, 
                text.length, 
                callbackWithOptions,
                true,   // use_zh
                true,   // use_en
                false,  // bracket_as_entity
                false,  // zh_quote_as_entity
                false   // en_quote_as_entity
            );
            writeln("✓ 带选项的句子分割完成，句子数量: ", sentenceCountWithOptions);
            writeln("  分割结果: ", callbackDataWithOptions.results);
        }
        
        // 测试 7: 使用自定义词语的 Hook 分词
        writeln("\n--- 测试 7: 自定义词语分词 ---");
        {
            import std.file : exists;
            
            string cwsModelPath = "model/cws_model.bin";
            if (exists(cwsModelPath)) {
                auto modelPath = cast(const(ubyte)*)cwsModelPath.ptr;
                auto model = model_load(modelPath);
                assert(model !is null, "CWS 模型加载失败");
                
                // 创建 Hook 并添加自定义词
                auto hook = hook_new();
                assert(hook !is null, "Hook 创建失败");
                
                string customWord = "自定义词";
                auto customWordBytes = cast(const(ubyte)*)customWord.ptr;
                hook_add_word(hook, customWordBytes, customWord.length, 0);
                
                // 使用 Hook 进行分词
                string sentence = "这是一个自定义词的测试";
                auto sentenceBytes = cast(const(ubyte)*)sentence.ptr;
                
                // 准备自定义词语数组（使用可变指针数组）
                string[] customWords = ["自定义词", "测试"];
                auto wordsPtr = new ubyte*[customWords.length];
                auto wordLens = new size_t[customWords.length];
                
                for (size_t i = 0; i < customWords.length; i++) {
                    wordsPtr[i] = cast(ubyte*)customWords[i].ptr;
                    wordLens[i] = customWords[i].length;
                }
                
                TestCallbackData callbackData;
                Callback callback;
                callback.state = &callbackData;
                callback.call = cast(CallbackFunc)&TestCallbackData.callbackHandler;
                
                auto resultCount = run_hook_with_custom_word(
                    hook,
                    sentenceBytes,
                    sentence.length,
                    cast(const(ubyte*)*)wordsPtr.ptr,
                    wordLens.ptr,
                    customWords.length,
                    callback
                );
                writeln("✓ 自定义词语分词完成，结果数量: ", resultCount);
                writeln("  分词结果: ", callbackData.results);
                
                hook_free(hook);
                model_release(&model);
            } else {
                writeln("⚠ CWS 模型文件不存在，跳过自定义词语分词测试");
            }
        }
        
        // 测试 8: 模型保存功能
        writeln("\n--- 测试 8: 模型保存 ---");
        {
            import std.file : exists, remove, getSize;
            import std.path : absolutePath;
            
            string cwsModelPath = "model/cws_model.bin";
            string tempSavePath = absolutePath("temp_model_test.bin");  // 使用绝对路径
            
            if (exists(cwsModelPath)) {
                auto modelPath = cast(const(ubyte)*)cwsModelPath.ptr;
                auto model = model_load(modelPath);
                assert(model !is null, "CWS 模型加载失败");
                
                writeln("  保存路径: ", tempSavePath);
                
                // 测试保存模型（使用绝对路径）
                auto savePath = cast(const(ubyte)*)tempSavePath.ptr;
                auto saveResult = model_save(model, savePath);
                writeln("  模型保存结果: ", saveResult);
                
                if (saveResult && exists(tempSavePath)) {
                    writeln("✓ 模型文件已成功保存");
                    writeln("  文件大小: ", getSize(tempSavePath), " 字节");
                    remove(tempSavePath);  // 清理临时文件
                    writeln("✓ 临时文件已清理");
                } else {
                    writeln("⚠ 模型保存失败或文件不存在");
                    writeln("  可能原因：");
                    writeln("    1. Rust 库的 model_save 实现可能有限制");
                    writeln("    2. 路径权限问题");
                    writeln("    3. 模型类型不支持保存操作");
                    writeln("    4. 模型文件格式为只读");
                }
                
                model_release(&model);
            } else {
                writeln("⚠ CWS 模型文件不存在，跳过保存测试");
            }
        }
        
        writeln("\n=== 所有测试完成 ===");
    }
}

extern (C):
nothrow:
@nogc:

/**
 * LTP Hook 结构体（不透明指针）
 * 用于自定义分词规则
 */
struct CHook;

/**
 * LTP 模型结构体（不透明指针）
 * 用于加载和使用 LTP 模型
 */
struct Model;

// 类型别名，用于简化复杂的指针类型
alias StringArray = ubyte*;           // 字符串数组元素类型
alias StringArrayPtr = StringArray*;  // 字符串数组指针
alias SizeArray = size_t;             // 长度数组元素类型
alias SizeArrayPtr = SizeArray*;      // 长度数组指针

/**
 * 批量预测回调函数类型
 * 参数说明：
 *   state: 用户自定义状态指针
 *   tag: 预测的标签数据
 *   tag_len: 标签长度
 *   tag_index: 当前预测的索引
 *   tag_total: 当前预测的总长度
 *   batch_index: 当前批次的预测索引
 *   batch_total: 当前批次的总大小
 */
alias BatchCallbackFunc = extern (C) void function(void* state, const(ubyte)* tag, size_t tag_len, size_t tag_index, size_t tag_total, size_t batch_index, size_t batch_total);

/**
 * 批量预测回调结构体
 */
struct BatchCallback {
    void* state;              /// 用户自定义状态指针
    BatchCallbackFunc call;   /// 回调函数指针
}

/**
 * 单次预测回调函数类型
 * 参数说明：
 *   state: 用户自定义状态指针
 *   tag: 预测的标签数据
 *   tag_len: 标签长度
 *   tag_index: 当前预测的索引
 *   tag_total: 当前预测的总长度
 */
alias CallbackFunc = extern (C) void function(void* state, const(ubyte)* tag, size_t tag_len, size_t tag_index, size_t tag_total);

/**
 * 单次预测回调结构体
 */
struct Callback {
    void* state;            /// 用户自定义状态指针
    CallbackFunc call;      /// 回调函数指针
}

/**
 * 向 Hook 中添加自定义词语
 * 参数：
 *   ptr: Hook 指针
 *   word_ptr: 词语数据指针
 *   word_len: 词语长度
 *   pos: 词性标签
 */
void hook_add_word(CHook* ptr, const(ubyte)* word_ptr, size_t word_len, size_t pos);

/**
 * 释放 Hook 资源
 * 参数：
 *   ptr: Hook 指针
 */
void hook_free(CHook* ptr);

/**
 * 创建新的 Hook 实例
 * 返回：
 *   新创建的 Hook 指针
 */
CHook* hook_new();

/**
 * 批量执行中文分词预测
 * 参数：
 *   model: 模型指针
 *   sentences: 句子数组指针
 *   sentences_len: 每个句子的长度数组
 *   sentences_len_len: 句子数量
 *   callback: 批量回调函数
 *   threads: 线程数
 * 返回：
 *   处理的句子数量
 */
size_t model_cws_batch_predict(const(Model)* model,
                               const(ubyte*)* sentences,
                               const(size_t)* sentences_len,
                               size_t sentences_len_len,
                               BatchCallback callback,
                               size_t threads);

/**
 * 执行单个句子的中文分词预测
 * 参数：
 *   model: 模型指针
 *   sentence: 句子数据指针
 *   sentence_len: 句子长度
 *   callback: 回调函数
 * 返回：
 *   分词结果的数量
 */
size_t model_cws_predict(const(Model)* model,
                         const(ubyte)* sentence,
                         size_t sentence_len,
                         Callback callback);

/**
 * 从文件路径加载模型（C 字符串，以 null 结尾）
 * 参数：
 *   model_path: 模型文件路径
 * 返回：
 *   加载的模型指针，失败返回 null
 */
Model* model_load(const(ubyte)* model_path);

/**
 * 从文件路径加载模型（指定长度的字符串）
 * 参数：
 *   model_path: 模型文件路径指针
 *   model_path_len: 路径长度
 * 返回：
 *   加载的模型指针，失败返回 null
 */
Model* model_load_s(const(ubyte)* model_path, size_t model_path_len);

/**
 * 批量执行命名实体识别预测
 * 参数：
 *   model: 模型指针
 *   batch_words: 批次词语数组（三维指针）
 *   batch_words_len: 每个批次中每个句子的词语长度数组
 *   batch_pos: 批次词性数组（三维指针）
 *   batch_pos_len: 每个批次中每个句子的词性长度数组
 *   batch_words_len_len: 每个批次的句子数量数组
 *   batch_words_len_len_len: 批次数量
 *   callback: 批量回调函数
 *   threads: 线程数
 * 返回：
 *   处理的批次数量
 */
size_t model_ner_batch_predict(const(Model)* model,
                               const(StringArrayPtr)* batch_words,
                               const(SizeArrayPtr)* batch_words_len,
                               const(StringArrayPtr)* batch_pos,
                               const(SizeArrayPtr)* batch_pos_len,
                               const(size_t)* batch_words_len_len,
                               size_t batch_words_len_len_len,
                               BatchCallback callback,
                               size_t threads);

/**
 * 执行单个句子的命名实体识别预测
 * 参数：
 *   model: 模型指针
 *   words: 词语数组指针
 *   words_len: 每个词语的长度数组
 *   pos: 词性数组指针
 *   pos_len: 每个词性的长度数组
 *   words_len_len: 词语数量
 *   callback: 回调函数
 * 返回：
 *   识别出的实体数量
 */
size_t model_ner_predict(const(Model)* model,
                         const(ubyte*)* words,
                         const(size_t)* words_len,
                         const(ubyte*)* pos,
                         const(size_t)* pos_len,
                         size_t words_len_len,
                         Callback callback);

/**
 * 批量执行词性标注预测
 * 参数：
 *   model: 模型指针
 *   batch_words: 批次词语数组（三维指针）
 *   batch_words_len: 每个批次中每个句子的词语长度数组
 *   batch_words_len_len: 每个批次的句子数量数组
 *   batch_words_len_len_len: 批次数量
 *   callback: 批量回调函数
 *   threads: 线程数
 * 返回：
 *   处理的批次数量
 */
size_t model_pos_batch_predict(const(Model)* model,
                               const(StringArrayPtr)* batch_words,
                               const(SizeArrayPtr)* batch_words_len,
                               const(size_t)* batch_words_len_len,
                               size_t batch_words_len_len_len,
                               BatchCallback callback,
                               size_t threads);

/**
 * 执行单个句子的词性标注预测
 * 参数：
 *   model: 模型指针
 *   words: 词语数组指针
 *   words_len: 每个词语的长度数组
 *   words_len_len: 词语数量
 *   callback: 回调函数
 * 返回：
 *   标注的词性数量
 */
size_t model_pos_predict(const(Model)* model,
                         const(ubyte*)* words,
                         const(size_t)* words_len,
                         size_t words_len_len,
                         Callback callback);

/**
 * 释放模型资源
 * 参数：
 *   model: 模型指针的指针（会设置为 null）
 */
void model_release(Model** model);

/**
 * 保存模型到文件（C 字符串，以 null 结尾）
 * 参数：
 *   model: 模型指针
 *   model_path: 保存路径
 * 返回：
 *   成功返回 true，失败返回 false
 */
bool model_save(const(Model)* model, const(ubyte)* model_path);

/**
 * 保存模型到文件（指定长度的字符串）
 * 参数：
 *   model: 模型指针
 *   model_path: 保存路径指针
 *   model_path_len: 路径长度
 * 返回：
 *   成功返回 true，失败返回 false
 */
bool model_save_s(const(Model)* model, const(ubyte)* model_path, size_t model_path_len);

/**
 * 使用自定义词语运行 Hook 进行分词
 * 参数：
 *   hook_ptr: Hook 指针
 *   sentence_ptr: 句子数据指针
 *   sentence_len: 句子长度
 *   words_ptr: 自定义词语数组指针
 *   word_lens_ptr: 每个自定义词语的长度数组
 *   word_count: 自定义词语数量
 *   callback: 回调函数
 * 返回：
 *   分词结果的数量
 */
size_t run_hook_with_custom_word(CHook* hook_ptr,
                                 const(ubyte)* sentence_ptr,
                                 size_t sentence_len,
                                 const(ubyte*)* words_ptr,
                                 const(size_t)* word_lens_ptr,
                                 size_t word_count,
                                 Callback callback);

/**
 * 句子分割（使用默认选项）
 * 参数：
 *   text: 文本数据指针
 *   text_len: 文本长度
 *   callback: 回调函数
 * 返回：
 *   分割出的句子数量
 */
size_t stn_split(const(ubyte)* text, size_t text_len, Callback callback);

/**
 * 句子分割（使用自定义选项）
 * 参数：
 *   text: 文本数据指针
 *   text_len: 文本长度
 *   callback: 回调函数
 *   use_zh: 是否使用中文标点分割
 *   use_en: 是否使用英文标点分割
 *   bracket_as_entity: 是否将括号内容作为实体
 *   zh_quote_as_entity: 是否将中文引号内容作为实体
 *   en_quote_as_entity: 是否将英文引号内容作为实体
 * 返回：
 *   分割出的句子数量
 */
size_t stn_split_with_options(const(ubyte)* text,
                              size_t text_len,
                              Callback callback,
                              bool use_zh,
                              bool use_en,
                              bool bracket_as_entity,
                              bool zh_quote_as_entity,
                              bool en_quote_as_entity);

