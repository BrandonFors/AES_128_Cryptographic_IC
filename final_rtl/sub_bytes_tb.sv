module SUB_BYTES_module_tb#(
	parameter N_width = 128
)();
    logic [N_width-1:0] data;
    logic clk = 0;
    logic decrypt = 0;
    logic [2:0] iterator;
    logic [N_width-1:0] out;

    logic [31:0] s_lookup_in_wire;
    logic [31:0] s_lookup_out_wire;



    s_compute_32_module s_lookup_32(.data(s_lookup_in_wire), .decrypt(decrypt), .result(s_lookup_out_wire));

    SUB_BYTES_module uut(
        .data(data),
        .sub_table(s_lookup_out_wire),
        .result(out)
    );

    always_comb begin
   	    s_lookup_in_wire = data[31:0];
    end

    always #10 clk = ~clk;
    initial begin
        // round 1
        iterator <= 0;
        @(negedge clk)
        data = 128'h00102030405060708090a0b0c0d0e0f0;
        while(iterator < 3) begin
            @(negedge clk)
            iterator <= iterator + 1;
            data <= {out[95:0], out[127:96]};
        end
        @(negedge clk)
        assert(data == 128'h63cab7040953d051cd60e0e7ba70e18c) else $error("data=%h", data);
        iterator <= 0;
        // round 2
        @(negedge clk)
        data =  128'h89d810e8855ace682d1843d8cb128fe4;

        while(iterator < 3) begin
            @(negedge clk)
            iterator <= iterator + 1;
            data <= {out[95:0], out[127:96]};
        end
        @(negedge clk)
        assert(data == 128'ha761ca9b97be8b45d8ad1a611fc97369) else $error("data=%h", data);
        $finish;
    end


endmodule
