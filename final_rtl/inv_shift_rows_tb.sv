module INV_SHIFT_ROWS_module_tb#(
	parameter N_width = 128
)();
    logic [N_width-1:0] data;
    logic [N_width-1:0] result;

    INV_SHIFT_ROWS_module uut(
        .data(data),
        .result(result)
    );
    initial begin
        // round 1
        data = 128'h7ad5fda789ef4e272bca100b3d9ff59f;
        #10 assert(result == 128'h7a9f102789d5f50b2beffd9f3dca4ea7) else $error("result=%h", result);
        // round 2
        data = 128'h54d990a16ba09ab596bbf40ea111702f;
        #10 assert(result == 128'h5411f4b56bd9700e96a0902fa1bb9aa1) else $error("result=%h", result);
        // round 3
        data = 128'h3e1c22c0b6fcbf768da85067f6170495;
        #10 assert(result == 128'h3e175076b61c04678dfc2295f6a8bfc0) else $error("result=%h", result);
        // round 4
        data = 128'hb458124c68b68a014b99f82e5f15554c;
        #10 assert(result == 128'hb415f8016858552e4bb6124c5f998a4c) else $error("result=%h", result);
        // round 5
        data = 128'he8dab6901477d4653ff7f5e2e747dd4f;
        #10 assert(result == 128'he847f56514dadde23f77b64fe7f7d490) else $error("result=%h", result);
    end


endmodule
