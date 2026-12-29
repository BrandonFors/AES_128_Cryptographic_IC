module KEY_EXP_module_tb();
    logic [127:0] key;
    logic clk = 0;
    logic decrypt = 0;
    logic [3:0] round;
    logic [127:0] next_key;

    logic [31:0] s_compute_in_wire;
    logic [31:0] s_compute_out_wire;

    s_compute_32_module s_compute_32(.data(s_compute_in_wire), .decrypt(decrypt), .result(s_compute_out_wire));

    KEY_EXP_module uut(
        .cur_key(key),
        .subbed(s_compute_out_wire),
        .round(round),
        .next_key(next_key)
    );


    always_comb begin
   	    s_compute_in_wire = {key[23:0], key[31:24]};
    end



    initial begin

        key = 128'h2b7e151628aed2a6abf7158809cf4f3c;
        round = 1;
        #10 assert(next_key ==
            128'ha0fafe1788542cb123a339392a6c7605
        ) else $error("next_key=%h", next_key);
        key = 128'h000102030405060708090a0b0c0d0e0f;
        round = 1;
        #10 assert(next_key ==
            128'hd6aa74fdd2af72fadaa678f1d6ab76fe
        ) else $error("next_key=%h", next_key);
        key = 128'h3caaa3e8a99f9deb50f3af57adf622aa;
        round = 6;
        #10 assert(next_key ==
            128'h5e390f7df7a69296a7553dc10aa31f6b
        ) else $error("next_key=%h", next_key);
        $finish;
    end
endmodule
