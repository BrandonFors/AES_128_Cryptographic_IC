module ADD_ROUND_KEY_module_tb#(
	parameter N_width = 128
)();
  logic [N_width-1:0] key;
  logic [N_width-1:0] data;
  logic [N_width-1:0] result;

    ADD_ROUND_KEY_module uut(
        .key(key),
        .data(data),
        .result(result)
    );

    initial begin
        // round 0
        key =  128'h2b7e151628aed2a6abf7158809cf4f3c;
        data = 128'h3243f6a8885a308d313198a2e0370734;
        #10 assert(result == 128'h193de3bea0f4e22b9ac68d2ae9f84808) else $error("result=%h", result);
        // round 1
        key = 128'ha0fafe1788542cb123a339392a6c7605;
        data = 128'h046681e5e0cb199a48f8d37a2806264c;
        #10 assert(result == 128'ha49c7ff2689f352b6b5bea43026a5049) else $error("result=%h", result);
        // round 2
        key = 128'hf2c295f27a96b9435935807a7359f67f;
        data = 128'h584dcaf11b4b5aacdbe7caa81b6bb0e5;
        #10 assert(result == 128'haa8f5f0361dde3ef82d24ad26832469a) else $error("result=%h", result);
        // round 3
        key = 128'h3d80477d4716fe3e1e237e446d7a883b;
        data = 128'h75ec0993200b633353c0cf7cbb25d0dc;
        #10 assert(result == 128'h486c4eee671d9d0d4de3b138d65f58e7) else $error("result=%h", result);
        // round 4
        key = 128'hef44a541a8525b7fb671253bdb0bad00;
        data = 128'h0fd6daa9603138bf6fc0106b5eb31301;
        #10 assert(result == 128'he0927fe8c86363c0d9b1355085b8be01) else $error("result=%h", result);
        // round 5
        key = 128'hd4d1c6f87c839d87caf2b8bc11f915bc;
        data = 128'h25d1a9adbd11d168b63a338e4c4cc0b0;
        #10 assert(result == 128'hf1006f55c1924cef7cc88b325db5d50c) else $error("result=%h", result);
        $finish;
    end


endmodule
