module MIX_COLUMNS_module_tb#(
	parameter N_width = 128
)();
    logic [N_width-1:0] data;
    logic clk = 0;
    logic decrypt = 0;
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
        iterator <= 0;
        @(negedge clk)
        data = 128'h6353e08c0960e104cd70b751bacad0e7;
        @(negedge clk)
        assert(out == 128'h5f72641557f5bc92f7be3b291db9f91a) else $error("out=%h", out);

        // round 2
        @(negedge clk)
        data =  128'ha7be1a6997ad739bd8c9ca451f618b61;

        @(negedge clk)
        assert(out == 128'hff87968431d86a51645151fa773ad009) else $error("out=%h", out);
        $finish;

        // keeping just in case there is room for this operation to be fully combinational
        // round 1
        data = 128'h6353e08c0960e104cd70b751bacad0e7;
        #10 assert(data == 128'h5f72641557f5bc92f7be3b291db9f91a) else $error("result=%h", data);
        // round 2
        data = 128'ha7be1a6997ad739bd8c9ca451f618b61;
        #10 assert(data == 128'hff87968431d86a51645151fa773ad009) else $error("result=%h", data);
        // round 3
        data = 128'h3bd92268fc74fb735767cbe0c0590e2d;
        #10 assert(data == 128'h4c9c1e66f771f0762c3f868e534df256) else $error("result=%h", data);
        // round 4
        data = 128'h2d6d7ef03f33e334093602dd5bfb12c7;
        #10 assert(data == 128'h6385b79ffc538df997be478e7547d691) else $error("result=%h", data);
        // round 5
        data = 128'h36339d50f9b539269f2c092dc4406d23;
        #10 assert(data == 128'hf4bcd45432e554d075f1d6c51dd03b3c) else $error("result=%h", data);
    end


endmodule
