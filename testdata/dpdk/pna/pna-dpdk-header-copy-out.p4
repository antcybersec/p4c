// SPDX-FileCopyrightText: 2026 Anant Kumar
//
// SPDX-License-Identifier: Apache-2.0

#include <core.p4>
#include <pna.p4>

header H {
    bit<8> a;
    bit<8> b;
}
struct Headers {
    H h;
    H g;
    H k;
    H m;
    H n;
}
struct Metadata {}

parser MainParser(packet_in pkt, out Headers hdr, inout Metadata meta,
                  in pna_main_parser_input_metadata_t istd) {
    state start {
        pkt.extract(hdr.h);
        pkt.extract(hdr.g);
        pkt.extract(hdr.k);
        pkt.extract(hdr.m);
        pkt.extract(hdr.n);
        transition accept;
    }
}
control PreControl(in Headers hdr, inout Metadata meta,
                   in pna_pre_input_metadata_t istd,
                   inout pna_pre_output_metadata_t ostd) {
    apply {}
}
control Inc(inout H h) {
    apply { h.a = h.a + 1; }
}
control MainControl(inout Headers hdr, inout Metadata meta,
                    in pna_main_input_metadata_t istd,
                    inout pna_main_output_metadata_t ostd) {
    Inc() inc;
    H y;
    // This copy of y back into hdr.m is visited before the copy into y.
    action copy_back() { hdr.m = y; }
    table t {
        actions = { copy_back; }
        default_action = copy_back;
    }
    H z;
    // z is copied into a header other than the one it is copied from, so
    // writing z must not write hdr.k.
    action copy_other() { hdr.n = z; }
    table u {
        actions = { copy_other; }
        default_action = copy_other;
    }
    apply {
        // The local is written before it is copied into hdr.h, so the copy
        // must not be dropped.
        H x = { hdr.h.b, 7 };
        hdr.h = x;
        // Inlining copies both headers through the same local.
        inc.apply(hdr.g);
        inc.apply(hdr.k);
        y = hdr.m;
        y.a = 5;
        t.apply();
        z = hdr.k;
        z.b = 9;
        u.apply();
        send_to_port((PortId_t)1);
    }
}
control MainDeparser(packet_out pkt, in Headers hdr, in Metadata meta,
                     in pna_main_output_metadata_t ostd) {
    apply { pkt.emit(hdr); }
}
PNA_NIC(MainParser(), PreControl(), MainControl(), MainDeparser()) main;
