module test_alias_docs;

/**
 * 测试别名注释
 */
import std.stdio;
import etc.ltp.postags;

void main() {
    // 将鼠标悬停在 isNoun 上应该能看到完整的文档注释
    auto pos = POSTag.n;
    
    if (POSTagHelper.isNoun(pos)) {
        writeln("这是名词");
    }
    
    // 测试所有函数
    writeln("isNoun: ", POSTagHelper.isNoun(POSTag.n));
    writeln("isVerb: ", POSTagHelper.isVerb(POSTag.v));
    writeln("isAdjective: ", POSTagHelper.isAdjective(POSTag.a));
    writeln("isFunctionWord: ", POSTagHelper.isFunctionWord(POSTag.c));
    writeln("isProperNoun: ", POSTagHelper.isProperNoun(POSTag.ns));
}
