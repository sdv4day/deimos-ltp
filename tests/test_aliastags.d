module test_aliastags;

/**
 * 测试 AliasSeq 优化的词性判断函数
 */
import std.stdio;
import std.format;
import etc.ltp.postags;

void main() {
    writeln("=== 测试 AliasSeq 优化的词性判断 ===\n");
    
    // 测试名词判断
    writeln("1. 名词类判断 (isNoun):");
    testCategory("名词", &POSTagHelper.isNoun, [
        POSTag.n: true,
        POSTag.ns: true,
        POSTag.nh: true,
        POSTag.ni: true,
        POSTag.v: false,
        POSTag.a: false,
    ]);
    
    // 测试动词判断
    writeln("\n2. 动词类判断 (isVerb):");
    testCategory("动词", &POSTagHelper.isVerb, [
        POSTag.v: true,
        POSTag.n: false,
        POSTag.a: false,
    ]);
    
    // 测试形容词判断
    writeln("\n3. 形容词类判断 (isAdjective):");
    testCategory("形容词", &POSTagHelper.isAdjective, [
        POSTag.a: true,
        POSTag.z: true,
        POSTag.v: false,
        POSTag.n: false,
    ]);
    
    // 测试虚词判断
    writeln("\n4. 虚词类判断 (isFunctionWord):");
    testCategory("虚词", &POSTagHelper.isFunctionWord, [
        POSTag.c: true,
        POSTag.p: true,
        POSTag.u: true,
        POSTag.wp: true,
        POSTag.n: false,
        POSTag.v: false,
    ]);
    
    // 测试专有名词判断
    writeln("\n5. 专有名词判断 (isProperNoun):");
    testCategory("专名", &POSTagHelper.isProperNoun, [
        POSTag.nh: true,
        POSTag.ni: true,
        POSTag.ns: true,
        POSTag.nz: true,
        POSTag.n: false,
        POSTag.v: false,
    ]);
    
    writeln("\n✓ 所有测试通过！");
}

/**
 * 测试某个分类判断函数
 */
void testCategory(string categoryName, 
                  bool function(POSTag) tester,
                  bool[POSTag] testCases) {
    foreach (pos, expected; testCases) {
        bool result = tester(pos);
        string status = (result == expected) ? "✓" : "✗";
        
        writefln("   %s %-6s -> %-5s (期望: %s)", 
            status, 
            POSTagHelper.toString(pos),
            result ? "true" : "false",
            expected ? "true" : "false");
        
        if (result != expected) {
            throw new Exception(format("测试失败: %s 的 %s 判断错误", 
                POSTagHelper.toString(pos), categoryName));
        }
    }
}
