module test_postags;

/**
 * 词性标注枚举测试程序
 * 演示 POSTag 的各种用法
 */
import std.stdio;
import std.format;
import std.string;
import std.array;
import etc.ltp.postags;

void main() {
    writeln("=== LTP 词性标注枚举测试 ===\n");
    
    // 测试 1: 从字符串转换为枚举
    writeln("1. 从字符串转换为枚举");
    {
        string[] tags = ["n", "v", "ns", "nh", "ni", "a", "d", "r"];
        foreach (tag; tags) {
            auto pos = POSTagHelper.fromString(tag);
            writeln(format("   %-4s -> %-25s (%s)", tag, POSTagHelper.description(pos), POSTagHelper.englishDescription(pos)));
        }
        writeln();
    }
    
    // 测试 2: 从枚举转换为字符串
    writeln("2. 从枚举转换为字符串");
    {
        auto pos = POSTag.ns;
        writeln("   POSTag.ns.toString() = ", POSTagHelper.toString(pos));
        writeln("   POSTag.ns.description() = ", POSTagHelper.description(pos));
        writeln();
    }
    
    // 测试 3: 词性分类判断
    writeln("3. 词性分类判断");
    {
        POSTag[] testTags = [
            POSTag.n,
            POSTag.nh,
            POSTag.ns,
            POSTag.v,
            POSTag.a,
            POSTag.c,
            POSTag.wp
        ];
        
        writeln("   词性         名词  动词  形容词  虚词  专有名词");
        writeln("   ------------------------------------------------------------------------------------");
        
        foreach (pos; testTags) {
            string tag = POSTagHelper.toString(pos);
            string desc = POSTagHelper.description(pos);
            
            bool isN = POSTagHelper.isNoun(pos);
            bool isV = POSTagHelper.isVerb(pos);
            bool isA = POSTagHelper.isAdjective(pos);
            bool isF = POSTagHelper.isFunctionWord(pos);
            bool isP = POSTagHelper.isProperNoun(pos);
            
            writeln(format("   %-4s %-8s %5s %5s %7s %5s %8s",
                tag, desc,
                isN ? "✓" : "",
                isV ? "✓" : "",
                isA ? "✓" : "",
                isF ? "✓" : "",
                isP ? "✓" : ""
            ));
        }
        writeln();
    }
    
    // 测试 4: 完整的词性列表
    writeln("4. 完整词性列表（863 词性标注集）");
    {
        writeln("   标签  中文描述              英文描述                 示例");
        writeln("   ------------------------------------------------------------------------------------");
        
        // 实词
        writeln("   【实词】");
        showPOSTag(POSTag.a, "美丽");
        showPOSTag(POSTag.b, "大型, 西式");
        showPOSTag(POSTag.c, "和, 虽然");
        showPOSTag(POSTag.d, "很");
        showPOSTag(POSTag.e, "哎");
        showPOSTag(POSTag.g, "茨, 甥");
        showPOSTag(POSTag.h, "阿, 伪");
        showPOSTag(POSTag.i, "百花齐放");
        showPOSTag(POSTag.j, "公检法");
        showPOSTag(POSTag.k, "界, 率");
        showPOSTag(POSTag.m, "一, 第一");
        showPOSTag(POSTag.n, "苹果");
        showPOSTag(POSTag.nd, "右侧");
        showPOSTag(POSTag.nh, "杜甫, 汤姆");
        showPOSTag(POSTag.ni, "保险公司");
        showPOSTag(POSTag.ns, "北京");
        showPOSTag(POSTag.nt, "近日, 明代");
        showPOSTag(POSTag.nz, "诺贝尔奖");
        showPOSTag(POSTag.o, "哗啦");
        showPOSTag(POSTag.p, "在, 把");
        showPOSTag(POSTag.q, "个");
        showPOSTag(POSTag.r, "我们");
        showPOSTag(POSTag.v, "跑, 学习");
        showPOSTag(POSTag.u, "的, 地");
        
        // 其他
        writeln();
        writeln("   【其他】");
        showPOSTag(POSTag.wp, "，。！");
        showPOSTag(POSTag.ws, "CPU");
        showPOSTag(POSTag.x, "萄, 翱");
        showPOSTag(POSTag.z, "瑟瑟，匆匆");
        
        writeln();
    }
    
    // 测试 5: 实际应用场景
    writeln("5. 实际应用场景示例");
    {
        // 模拟 LTP 分析结果
        struct WordWithPOS {
            string word;
            string posTag;
        }
        
        WordWithPOS[] sentence = [
            {"我", "r"},
            {"爱", "v"},
            {"北京", "ns"},
            {"天安门", "ns"}
        ];
        
        writeln("   句子：我爱北京天安门");
        writeln();
        writeln("   词语      词性标签  词性名称      是否专名  是否名词");
        writeln("   -------------------------------------------------------");
        
        foreach (wordPos; sentence) {
            auto pos = POSTagHelper.fromString(wordPos.posTag);
            string desc = POSTagHelper.description(pos);
            bool isProper = POSTagHelper.isProperNoun(pos);
            bool isNoun = POSTagHelper.isNoun(pos);
            
            writeln(format("   %-8s %-6s      %-10s    %-8s  %-8s",
                wordPos.word,
                wordPos.posTag,
                desc,
                isProper ? "是" : "否",
                isNoun ? "是" : "否"
            ));
        }
        writeln();
    }
    
    writeln("=== 测试完成 ===");
}

/**
 * 辅助函数：显示词性信息
 */
void showPOSTag(POSTag pos, string example) {
    string tag = POSTagHelper.toString(pos);
    string desc = POSTagHelper.description(pos);
    string engDesc = POSTagHelper.englishDescription(pos);
    
    writeln(format("   %-4s  %-18s  %-22s  %s",
        tag, desc, engDesc, example));
}
