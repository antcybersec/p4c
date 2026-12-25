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

control MainControl(inout Headers hdr, inout Metadata meta, in pna_main_input_metadata_t istd, inout pna_main_output_metadata_t ostd) {
    @name("MainControl.y") H y_0;
    @name("MainControl.z") H z_0;
    @name("MainControl.x") H x_0;
    @name("MainControl.h_0") H h_0;
    @name("MainControl.copy_back") action copy_back() {
        hdr.m = y_0;
    }
    @name("MainControl.t") table t_0 {
        actions = {
            copy_back();
        }
        default_action = copy_back();
    }
    @name("MainControl.copy_other") action copy_other() {
        hdr.n = z_0;
    }
    @name("MainControl.u") table u_0 {
        actions = {
            copy_other();
        }
        default_action = copy_other();
    }
    @hidden action pnadpdkheadercopyout38() {
        y_0.setInvalid();
        z_0.setInvalid();
        x_0.setValid();
        x_0.a = hdr.h.b;
        x_0.b = 8w7;
        hdr.h = x_0;
        h_0 = hdr.g;
        h_0.a = h_0.a + 8w1;
        hdr.g = h_0;
        h_0 = hdr.k;
        h_0.a = h_0.a + 8w1;
        hdr.k = h_0;
        y_0 = hdr.m;
        y_0.a = 8w5;
    }
    @hidden action pnadpdkheadercopyout70() {
        z_0 = h_0;
        z_0.b = 8w9;
    }
    @hidden action pnadpdkheadercopyout73() {
        send_to_port(32w1);
    }
    @hidden table tbl_pnadpdkheadercopyout38 {
        actions = {
            pnadpdkheadercopyout38();
        }
        const default_action = pnadpdkheadercopyout38();
    }
    @hidden table tbl_pnadpdkheadercopyout70 {
        actions = {
            pnadpdkheadercopyout70();
        }
        const default_action = pnadpdkheadercopyout70();
    }
    @hidden table tbl_pnadpdkheadercopyout73 {
        actions = {
            pnadpdkheadercopyout73();
        }
        const default_action = pnadpdkheadercopyout73();
    }
    apply {
        tbl_pnadpdkheadercopyout38.apply();
        t_0.apply();
        tbl_pnadpdkheadercopyout70.apply();
        u_0.apply();
        tbl_pnadpdkheadercopyout73.apply();
    }
}

control MainDeparser(packet_out pkt, in Headers hdr, in Metadata meta, in pna_main_output_metadata_t ostd) {
    @hidden action pnadpdkheadercopyout78() {
        pkt.emit<H>(hdr.h);
        pkt.emit<H>(hdr.g);
        pkt.emit<H>(hdr.k);
        pkt.emit<H>(hdr.m);
        pkt.emit<H>(hdr.n);
    }
    @hidden table tbl_pnadpdkheadercopyout78 {
        actions = {
            pnadpdkheadercopyout78();
        }
        const default_action = pnadpdkheadercopyout78();
    }
    apply {
        tbl_pnadpdkheadercopyout78.apply();
    }
}

PNA_NIC<Headers, Metadata, Headers, Metadata>(MainParser(), PreControl(), MainControl(), MainDeparser()) main;
