module INV_MIX_COLUMNS_module_tb#(
	parameter N_width = 128
)();
    logic [N_width-1:0] data;
    logic clk = 0;
    logic decrypt = 1;
    logic [2:0] iterator;
    logic [N_width-1:0] out;

    MIX_COLUMNS_module uut(
        .data(data),
        .decrypt(decrypt),
        .result(out)
    );
    always #10 clk = ~clk;

    initial begin
        // round 1
        data = 128'he9f74eec023020f61bf2ccf2353c21c7;
        @(negedge clk)
        assert(out == 128'h54d990a16ba09ab596bbf40ea111702f) else $error("data=%h", out);
        // round 2
        @(negedge clk)
        data =  128'hbaa03de7a1f9b56ed5512cba5f414d23;
        @(negedge clk)
        assert(out == 128'h3e1c22c0b6fcbf768da85067f6170495) else $error("data=%h", out);
        $finish;
    end


endmodule
