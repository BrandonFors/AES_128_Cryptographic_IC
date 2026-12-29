module SHIFT_ROWS_module_tb#(
	parameter N_width = 128
)();
    logic [N_width-1:0] data;
    logic [N_width-1:0] result;

    SHIFT_ROWS_module uut(
        .data(data),
        .result(result)
    );
    initial begin
        // round 1
        data = 128'h63cab7040953d051cd60e0e7ba70e18c;
        #10 assert(result == 128'h6353e08c0960e104cd70b751bacad0e7) else $error("result=%h", result);
        // round 2
        data = 128'ha761ca9b97be8b45d8ad1a611fc97369;
        #10 assert(result == 128'ha7be1a6997ad739bd8c9ca451f618b61) else $error("result=%h", result);
        // round 3
        data = 128'h3b59cb73fcd90ee05774222dc067fb68;
        #10 assert(result == 128'h3bd92268fc74fb735767cbe0c0590e2d) else $error("result=%h", result);
        // round 4
        data = 128'h2dfb02343f6d12dd09337ec75b36e3f0;
        #10 assert(result == 128'h2d6d7ef03f33e334093602dd5bfb12c7) else $error("result=%h", result);
        // round 5
        data = 128'h36400926f9336d2d9fb59d23c42c3950;
        #10 assert(result == 128'h36339d50f9b539269f2c092dc4406d23) else $error("result=%h", result);
    end


endmodule
