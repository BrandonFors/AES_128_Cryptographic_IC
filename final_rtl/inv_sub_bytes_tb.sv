module INV_SUB_BYTES_module_tb#(
	parameter N_width = 128
)();
    logic [N_width-1:0] data;
    logic decrypt = 1;
    logic clk = 0;
    logic [2:0] iterator;
    logic [N_width-1:0] out;

    logic [31:0] s_inv_lookup_in_wire;
    logic [31:0] s_inv_lookup_out_wire;

    s_compute_32_module s_inv_lookup_32(.data(s_inv_lookup_in_wire), .decrypt(decrypt), .result(s_inv_lookup_out_wire));

    SUB_BYTES_module uut(
        .data(data),
        .sub_table(s_inv_lookup_out_wire),
        .result(out)
    );

    always_comb begin
   	    s_inv_lookup_in_wire = data[31:0];
    end

    always #10 clk = ~clk;
    initial begin
        // round 1
        iterator <= 0;
        @(negedge clk)
        data = 128'h7a9f102789d5f50b2beffd9f3dca4ea7;
        while(iterator < 3) begin
            @(negedge clk)
            iterator <= iterator + 1;
            data <= {out[95:0], out[127:96]};
        end
        @(negedge clk)
        assert(data == 128'hbd6e7c3df2b5779e0b61216e8b10b689) else $error("data=%h", data);
        iterator <= 0;
        // round 2
        @(negedge clk)
        data =  128'h3e175076b61c04678dfc2295f6a8bfc0;

        while(iterator < 3) begin
            @(negedge clk)
            iterator <= iterator + 1;
            data <= {out[95:0], out[127:96]};
        end
        @(negedge clk)
        assert(data == 128'hd1876c0f79c4300ab45594add66ff41f) else $error("data=%h", data);
        $finish;
    end


endmodule
