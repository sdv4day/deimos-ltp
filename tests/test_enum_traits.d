module test_enum_traits;

import std.stdio;
import std.traits : EnumMembers;

enum POSTag {
    a, b, c, n, ns, v
}

void main() {
    writeln("Testing __traits(identifier):");
    foreach (member; EnumMembers!POSTag) {
        string name = __traits(identifier, member);
        writeln("  Member: ", member, " -> Identifier: '", name, "'");
    }
    
    writeln("\nDirect enum names:");
    writeln("  POSTag.a = ", POSTag.a);
    writeln("  POSTag.n = ", POSTag.n);
    writeln("  POSTag.ns = ", POSTag.ns);
}
