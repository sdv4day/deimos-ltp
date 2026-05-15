/+ dub.sdl:
    name "test"
    dependency "deimos-ltp" version="*" path="../"
+/

import std.stdio;
import etc.ltp.utils;
import std.file:readText;

void main()
{
	version(Windows){
		import core.sys.windows.windows;
		SetConsoleCP(65001);
		SetConsoleOutputCP( 65001 );
	}

    auto rtext = readText("../tests/test_corpus_5000_full.txt");
    auto sentences = splitSentencesPure(rtext);
    
    foreach (item; sentences) {
        writeln(item);
    }
}

auto split(string text)
{
    /*
    // 精简左侧/右侧的空格
    import std.string : strip;
    */
    // 过滤不可见字符
    import std.uni : isControl;
    import std.array : array;
    import std.algorithm.iteration : filter;
    import std.conv : to,dtext;
    //text = strip(text);
    auto dstr = dtext(text); 

    auto ddstr = dstr.filter!(c => !isControl(c));

    //return ddstr.to!string();
    return "";
}