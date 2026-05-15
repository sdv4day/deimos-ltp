/**
 * LTP 在线分析器模块
 * 
 * 通过 HTTP API 访问在线 LTP 服务
 * API URL: https://ltp-ltp.hf.space/api
 * OpenAPI Schema: https://ltp-ltp.hf.space/openapi.json
 * 
 * 使用 POST 方法进行分词、词性标注、依存句法分析等
 */
module etc.ltp.ltpcloud;

import std.stdio;
import std.string;
import std.json;
import std.array;
import std.exception;
import std.conv : to;
import std.datetime : dur;
import etc.ltp.postags;
import etc.ltp.iface;

// 使用 requests 库进行 HTTP 请求
import requests;


/**
 * LTP 在线分析器类
 * 
 * 通过 HTTP POST 请求访问在线 LTP 服务
 * 实现 ILTPAnalyzer 统一接口
 * 
 * 使用示例：
 * ```d
 * import etc.ltp.interface;  // 导入统一接口
 * import etc.ltp.ltpcloud;
 * 
 * // 使用统一接口
 * ILTPAnalyzer analyzer = new LTPAnalyzerCloud();
 * auto result = analyzer.analyze("我爱北京");
 * writeln(result.words.length);
 * 
 * // 或直接使用具体类
 * auto cloudAnalyzer = new LTPAnalyzerCloud();
 * auto cloudResult = cloudAnalyzer.analyze("我爱北京");
 * ```
 */
class LTPAnalyzerCloud : ILTPAnalyzer {
private:
    string apiUrl;        ///< API 地址
    string proxyUrl;      ///< 代理服务器地址
    double timeout;       ///< 超时时间（秒）
    
public:
    /**
     * 构造函数
     * 
     * 参数：
     *   apiUrl: LTP API 地址（默认: "https://ltp-ltp.hf.space/api"）
     *   timeout: 请求超时时间（默认: 30 秒）
     */
    this(string apiUrl = "https://ltp-ltp.hf.space/api", double timeout = 30.0) {
        this.apiUrl = apiUrl;
        this.timeout = timeout;
        this.proxyUrl = "";
    }
    
    /**
     * 设置代理服务器
     * 
     * 参数：
     *   proxyUrl: 代理服务器地址（如 "http://proxy.example.com:8080"）
     * 
     * 示例：
     * ```d
     * analyzer.setProxy("http://127.0.0.1:7890");
     * ```
     */
    void setProxy(string proxyUrl) {
        this.proxyUrl = proxyUrl;
    }
    
    /**
     * 清除代理设置
     */
    void clearProxy() {
        this.proxyUrl = "";
    }
    
    /**
     * 设置超时时间
     * 
     * 参数：
     *   seconds: 超时时间（秒）
     */
    void setTimeout(double seconds) {
        this.timeout = seconds;
    }
    
    /**
     * 分析单个句子
     * 
     * 参数：
     *   sentence: 待分析的中文句子
     * 
     * 返回：
     *   CloudAnalysisResult - 包含分词、词性、依存关系等完整结果
     * 
     * 异常：
     *   Exception - 网络请求失败或 API 返回错误
     * 
     * 示例：
     * ```d
     * auto result = analyzer.analyzeCloud("我爱北京");
     * foreach (word; result.words) {
     *     writeln(word.text, " / ", word.pos);
     * }
     * ```
     */
    CloudAnalysisResult analyzeCloud(string sentence) {
        // 构建请求数据 - 直接是字符串数组
        JSONValue[] sentences;
        sentences ~= JSONValue(sentence);
        
        JSONValue requestBody = JSONValue(sentences);
        
        // 发送 POST 请求
        string response = sendPostRequest(requestBody);
        
        // 解析响应
        JSONValue jsonResponse = parseJSON(response);
        
        if (jsonResponse.type != JSONType.array || jsonResponse.array.length == 0) {
            throw new Exception("Invalid response from LTP API");
        }
        
        // 解析第一个句子的结果
        return parseItemResult(jsonResponse.array[0]);
    }
    
    /**
     * 批量分析多个句子
     * 
     * 参数：
     *   sentences: 待分析的句子数组
     * 
     * 返回：
     *   CloudAnalysisResult[] - 每个句子的分析结果
     * 
     * 示例：
     * ```d
     * string[] texts = ["第一句", "第二句"];
     * auto results = analyzer.analyzeBatchCloud(texts);
     * ```
     */
    CloudAnalysisResult[] analyzeBatchCloud(string[] sentences) {
        if (sentences.length == 0) {
            return [];
        }
        
        // 构建请求数据 - 直接是字符串数组
        JSONValue[] jsonSentences;
        foreach (sentence; sentences) {
            jsonSentences ~= JSONValue(sentence);
        }
        
        JSONValue requestBody = JSONValue(jsonSentences);
        
        // 发送 POST 请求
        string response = sendPostRequest(requestBody);
        
        // 解析响应
        JSONValue jsonResponse = parseJSON(response);
        
        if (jsonResponse.type != JSONType.array) {
            throw new Exception("Invalid response from LTP API");
        }
        
        // 解析所有句子的结果
        CloudAnalysisResult[] results;
        foreach (itemJson; jsonResponse.array) {
            results ~= parseItemResult(itemJson);
        }
        
        return results;
    }
    
    // ==================== ILTPAnalyzer 接口实现 ====================
    
    /**
     * 实现 ILTPAnalyzer.analyze 方法
     * 
     * 将云端的 CloudAnalysisResult 转换为统一的 UnifiedAnalysisResult
     */
    override UnifiedAnalysisResult analyze(string sentence) {
        // 调用原有的分析方法
        CloudAnalysisResult cloudResult = this.analyzeCloud(sentence);
        
        // 转换为统一格式
        UnifiedAnalysisResult unified;
        unified.text = cloudResult.text;
        
        // 转换分词结果
        foreach (cloudWord; cloudResult.words) {
            UnifiedWord word;
            word.text = cloudWord.text;
            word.pos = cloudWord.pos;
            word.offset = cloudWord.offset;
            word.length = cloudWord.length;
            word.parent = cloudWord.parent;
            word.relation = cloudWord.relation;
            
            unified.words ~= word;
        }
        
        // 转换命名实体
        foreach (cloudNE; cloudResult.nes) {
            UnifiedNamedEntity entity;
            entity.text = cloudNE.text;
            entity.type = cloudNE.ne;
            entity.offset = cloudNE.offset;
            entity.length = cloudNE.length;
            
            unified.entities ~= entity;
        }
        
        return unified;
    }
    
    /**
     * 实现 ILTPAnalyzer.analyzeBatch 方法
     */
    override UnifiedAnalysisResult[] analyzeBatch(string[] sentences) {
        // 调用原有的批量分析方法
        CloudAnalysisResult[] cloudResults = this.analyzeBatchCloud(sentences);
        
        // 转换为统一格式
        UnifiedAnalysisResult[] results;
        foreach (cloudResult; cloudResults) {
            UnifiedAnalysisResult unified;
            unified.text = cloudResult.text;
            
            foreach (cloudWord; cloudResult.words) {
                UnifiedWord word;
                word.text = cloudWord.text;
                word.pos = cloudWord.pos;
                word.offset = cloudWord.offset;
                word.length = cloudWord.length;
                word.parent = cloudWord.parent;
                word.relation = cloudWord.relation;
                
                unified.words ~= word;
            }
            
            foreach (cloudNE; cloudResult.nes) {
                UnifiedNamedEntity entity;
                entity.text = cloudNE.text;
                entity.type = cloudNE.ne;
                entity.offset = cloudNE.offset;
                entity.length = cloudNE.length;
                
                unified.entities ~= entity;
            }
            
            results ~= unified;
        }
        
        return results;
    }
    
    /**
     * 实现 ILTPAnalyzer.analyzerType 方法
     */
    override string analyzerType() {
        return "cloud";
    }
    
private:
    /**
     * 发送 POST 请求到 LTP API
     * 
     * 参数：
     *   requestBody: JSON 格式的请求体
     * 
     * 返回：
     *   string - API 响应的 JSON 字符串
     */
    string sendPostRequest(JSONValue requestBody) {
        // 序列化请求体
        string jsonString = requestBody.toString();
        
        try {
            // 创建 Request 对象
            auto rq = Request();
            
            // 设置超时（秒）
            rq.timeout = dur!"seconds"(cast(int)timeout);
            
            // 设置代理（如果配置了）
            if (proxyUrl.length > 0) {
                rq.proxy = proxyUrl;
            }

            // 禁止ssl的验证
            rq.sslSetVerifyPeer = false;
            
            // 发送 POST 请求，指定 Content-Type
            auto rs = rq.post(apiUrl, jsonString, "application/json");
            
            // 检查响应状态
            if (rs.code != 200) {
                throw new Exception("HTTP Error: " ~ to!string(rs.code));
            }
            
            // 返回响应体
            return cast(string)rs.responseBody.data;
        } catch (Exception e) {
            throw new Exception("Failed to send request to LTP API: " ~ e.msg);
        }
    }
    
    /**
     * 解析 Item 结果
     * 
     * 参数：
     *   itemJson: JSON 格式的 Item 对象
     * 
     * 返回：
     *   CloudAnalysisResult - 解析后的分析结果
     */
    CloudAnalysisResult parseItemResult(JSONValue itemJson) {
        CloudAnalysisResult result;
        
        // 解析文本
        if ("text" in itemJson.object) {
            result.text = itemJson["text"].str;
        }
        
        // 解析词语
        if ("words" in itemJson.object && itemJson["words"].type == JSONType.array) {
            foreach (wordJson; itemJson["words"].array) {
                result.words ~= parseWord(wordJson);
            }
        }
        
        // 解析命名实体
        if ("nes" in itemJson.object && itemJson["nes"].type == JSONType.array) {
            foreach (neJson; itemJson["nes"].array) {
                result.nes ~= parseNE(neJson);
            }
        }
        
        return result;
    }
    
    /**
     * 解析 Word 对象
     * 
     * 参数：
     *   wordJson: JSON 格式的 Word 对象
     * 
     * 返回：
     *   CloudWord - 解析后的词语信息
     */
    CloudWord parseWord(JSONValue wordJson) {
        CloudWord word;
        
        if ("id" in wordJson.object) {
            word.id = wordJson["id"].integer.to!int;
        }
        if ("text" in wordJson.object) {
            word.text = wordJson["text"].str;
        }
        if ("pos" in wordJson.object) {
            word.pos = wordJson["pos"].str;
        }
        if ("offset" in wordJson.object) {
            word.offset = wordJson["offset"].integer.to!int;
        }
        if ("length" in wordJson.object) {
            word.length = wordJson["length"].integer.to!int;
        }
        if ("parent" in wordJson.object) {
            word.parent = wordJson["parent"].integer.to!int;
        }
        if ("relation" in wordJson.object) {
            word.relation = wordJson["relation"].str;
        }
        
        // 解析 SRL Roles
        if ("roles" in wordJson.object && wordJson["roles"].type == JSONType.array) {
            foreach (roleJson; wordJson["roles"].array) {
                word.roles ~= parseSRLRole(roleJson);
            }
        }
        
        // 解析 Parents
        if ("parents" in wordJson.object && wordJson["parents"].type == JSONType.array) {
            foreach (parentJson; wordJson["parents"].array) {
                word.parents ~= parseParent(parentJson);
            }
        }
        
        return word;
    }
    
    /**
     * 解析 NE（命名实体）对象
     * 
     * 参数：
     *   neJson: JSON 格式的 NE 对象
     * 
     * 返回：
     *   CloudNE - 解析后的命名实体
     */
    CloudNE parseNE(JSONValue neJson) {
        CloudNE ne;
        
        if ("text" in neJson.object) {
            ne.text = neJson["text"].str;
        }
        if ("ne" in neJson.object) {
            ne.ne = neJson["ne"].str;
        }
        if ("offset" in neJson.object) {
            ne.offset = neJson["offset"].integer.to!int;
        }
        if ("length" in neJson.object) {
            ne.length = neJson["length"].integer.to!int;
        }
        
        return ne;
    }
    
    /**
     * 解析 SRLRole 对象
     * 
     * 参数：
     *   roleJson: JSON 格式的 SRLRole 对象
     * 
     * 返回：
     *   CloudSRLRole - 解析后的语义角色
     */
    CloudSRLRole parseSRLRole(JSONValue roleJson) {
        CloudSRLRole role;
        
        if ("text" in roleJson.object) {
            role.text = roleJson["text"].str;
        }
        if ("type" in roleJson.object) {
            role.type = roleJson["type"].str;
        }
        if ("offset" in roleJson.object) {
            role.offset = roleJson["offset"].integer.to!int;
        }
        if ("length" in roleJson.object) {
            role.length = roleJson["length"].integer.to!int;
        }
        
        return role;
    }
    
    /**
     * 解析 Parent 对象
     * 
     * 参数：
     *   parentJson: JSON 格式的 Parent 对象
     * 
     * 返回：
     *   CloudParent - 解析后的父节点信息
     */
    CloudParent parseParent(JSONValue parentJson) {
        CloudParent parent;
        
        if ("parent" in parentJson.object) {
            parent.parent = parentJson["parent"].integer.to!int;
        }
        if ("relate" in parentJson.object) {
            parent.relate = parentJson["relate"].str;
        }
        
        return parent;
    }
}

/**
 * 云分析结果结构
 * 
 * 包含分词、词性标注、命名实体识别、依存句法等完整信息
 */
struct CloudAnalysisResult {
    string text;              ///< 原始文本
    CloudWord[] words;        ///< 分词结果
    CloudNE[] nes;            ///< 命名实体
    
    /**
     * 转换为简化的 JSON 格式
     * 
     * 返回：
     *   JSONValue - JSON 格式的分析结果
     */
    JSONValue toJSON() {
        JSONValue obj;
        obj["text"] = JSONValue(text);
        
        JSONValue[] wordsArray;
        foreach (word; words) {
            wordsArray ~= word.toJSON();
        }
        obj["words"] = JSONValue(wordsArray);
        
        JSONValue[] nesArray;
        foreach (ne; nes) {
            nesArray ~= ne.toJSON();
        }
        obj["nes"] = JSONValue(nesArray);
        
        return obj;
    }
}

/**
 * 词语信息结构
 */
struct CloudWord {
    int id;                   ///< 词语 ID
    string text;              ///< 词语文本
    string pos;               ///< 词性标签
    int offset;               ///< 在原文中的偏移量
    int length;               ///< 词语长度
    int parent;               ///< 依存父节点 ID
    string relation;          ///< 依存关系
    CloudSRLRole[] roles;     ///< 语义角色
    CloudParent[] parents;    ///< 父节点列表
    
    /**
     * 获取词性枚举
     * 
     * 返回：
     *   POSTag - 词性枚举值
     */
    POSTag getPOSTag() {
        return POSTagHelper.fromString(pos);
    }
    
    /**
     * 转换为 JSON
     */
    JSONValue toJSON() {
        JSONValue obj;
        obj["id"] = JSONValue(cast(long)id);
        obj["text"] = JSONValue(text);
        obj["pos"] = JSONValue(pos);
        obj["offset"] = JSONValue(cast(long)offset);
        obj["length"] = JSONValue(cast(long)length);
        obj["parent"] = JSONValue(cast(long)parent);
        obj["relation"] = JSONValue(relation);
        
        JSONValue[] rolesArray;
        foreach (role; roles) {
            rolesArray ~= role.toJSON();
        }
        obj["roles"] = JSONValue(rolesArray);
        
        JSONValue[] parentsArray;
        foreach (parent; parents) {
            parentsArray ~= parent.toJSON();
        }
        obj["parents"] = JSONValue(parentsArray);
        
        return obj;
    }
}

/**
 * 命名实体结构
 */
struct CloudNE {
    string text;              ///< 实体文本
    string ne;                ///< 实体类型（Nh/Ni/Ns）
    int offset;               ///< 偏移量
    int length;               ///< 长度
    
    /**
     * 转换为 JSON
     */
    JSONValue toJSON() {
        JSONValue obj;
        obj["text"] = JSONValue(text);
        obj["ne"] = JSONValue(ne);
        obj["offset"] = JSONValue(cast(long)offset);
        obj["length"] = JSONValue(cast(long)length);
        return obj;
    }
}

/**
 * 语义角色结构
 */
struct CloudSRLRole {
    string text;              ///< 角色文本
    string type;              ///< 角色类型（ARG0/ARG1/ADV等）
    int offset;               ///< 偏移量
    int length;               ///< 长度
    
    /**
     * 转换为 JSON
     */
    JSONValue toJSON() {
        JSONValue obj;
        obj["text"] = JSONValue(text);
        obj["type"] = JSONValue(type);
        obj["offset"] = JSONValue(cast(long)offset);
        obj["length"] = JSONValue(cast(long)length);
        return obj;
    }
}

/**
 * 父节点信息结构
 */
struct CloudParent {
    int parent;               ///< 父节点 ID
    string relate;            ///< 关系类型
    
    /**
     * 转换为 JSON
     */
    JSONValue toJSON() {
        JSONValue obj;
        obj["parent"] = JSONValue(cast(long)parent);
        obj["relate"] = JSONValue(relate);
        return obj;
    }
}