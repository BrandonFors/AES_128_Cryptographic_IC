module KEY_EXP_module_tb();
    logic [127:0] key;
    logic clk = 0;
    logic decrypt = 0;
    logic [3:0] round;
    logic [127:0] prev_key;
    logic [31:0] w3_out_wire;
    logic [31:0] s_compute_in_wire;
    logic [31:0] s_compute_out_wire;

    s_compute_32_module s_compute_32(.data(s_compute_in_wire), .decrypt(decrypt), .result(s_compute_out_wire));

    INV_KEY_EXP_module uut(
        .cur_key(key),
        .subbed_in(s_compute_out_wire),
        .w3_out(w3_out_wire),
        .round(round),
        .prev_key(prev_key)
    );

    always_comb begin
   	    s_compute_in_wire = {w3_out_wire[23:0], w3_out_wire[31:24]};
    end

    initial begin
        key = 128'ha0fafe1788542cb123a339392a6c7605;
        round = 0;

        #10 assert(prev_key ==
            128'h2b7e151628aed2a6abf7158809cf4f3c
        ) else $error("prev_key=%h", prev_key);

        key = 128'h13111d7fe3944a17f307a78b4d2b30c5;
        round = 9;

        #10 assert(prev_key ==
            128'h549932d1f08557681093ed9cbe2c974e
        ) else $error("prev_key=%h", prev_key);
        $finish;
    end
endmodule
