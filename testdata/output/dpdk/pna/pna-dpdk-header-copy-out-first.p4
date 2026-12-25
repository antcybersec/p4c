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

struct Metadata {
}

parser MainParser(packet_in pkt, out Headers hdr, inout Metadata meta, in pna_main_parser_input_metadata_t istd) {
    state start {
        pkt.extract<H>(hdr.h);
        pkt.extract<H>(hdr.g);
        pkt.extract<H>(hdr.k);
        pkt.extract<H>(hdr.m);
        pkt.extract<H>(hdr.n);
        transition accept;
    }
}

control PreControl(in Headers hdr, inout Metadata meta, in pna_pre_input_metadata_t istd, inout pna_pre_output_metadata_t ostd) {
    apply {
    }
}

control Inc(inout H h) {
    apply {
        h.a = h.a + 8w1;
    }
}

control MainControl(inout Headers hdr, inout Metadata meta, in pna_main_input_metadata_t istd, inout pna_main_output_metadata_t ostd) {
    Inc() inc;
    H y;
    action copy_back() {
        hdr.m = y;
    }
    table t {
        actions = {
            copy_back();
        }
        default_action = copy_back();
    }
    H z;
    action copy_other() {
        hdr.n = z;
    }
    table u {
        actions = {
            copy_other();
        }
        default_action = copy_other();
    }
    apply {
        H x = (H){a = hdr.h.b,b = 8w7};
        hdr.h = x;
        inc.apply(hdr.g);
        inc.apply(hdr.k);
        y = hdr.m;
        y.a = 8w5;
        t.apply();
        z = hdr.k;
        z.b = 8w9;
        u.apply();
        send_to_port((PortId_t)32w1);
    }
}

control MainDeparser(packet_out pkt, in Headers hdr, in Metadata meta, in pna_main_output_metadata_t ostd) {
    apply {
        pkt.emit<Headers>(hdr);
    }
}

PNA_NIC<Headers, Metadata, Headers, Metadata>(MainParser(), PreControl(), MainControl(), MainDeparser()) main;
