module LOAD_DATA_module #(
parameter N_width = 128
)(
  input logic sdi,
  input logic [N_width-1:0] data,
  output logic [N_width-1:0] result
);
  always_comb begin
    result = {data[N_width-2:0], sdi};
  end

endmodule

module LOAD_KEY_module #(
parameter N_width = 128
)(
  input logic sdi,
  input logic [N_width-1:0] key,
  output logic [N_width-1:0] result
);
  always_comb begin
    result = {key[N_width-2:0], sdi};
  end

endmodule

module OUTPUT_module (
    input logic[127:0] data,
    input logic        cs,
    input logic        clk,
    output logic       sdo
);
    always_ff @(negedge clk) begin
        if(!cs) begin
            sdo       <= data[127];
        end
    end



endmodule

module ADD_ROUND_KEY_module #(
parameter N_width = 128
)(
  input logic [N_width-1:0] key,
  input logic [N_width-1:0] data,
  output logic [N_width-1:0] result
);
  // Section 5.1.4
  always_comb begin
  result = key ^ data;
  end

endmodule

module KEY_EXP_module (
    input logic [127:0] cur_key,
    input logic [31:0] subbed, // pass in a rotated and then subbed most significant word from the shared s_lookup_32_module
    input logic [3:0] round,
    output logic [127:0] next_key
  );

  function automatic [31:0] rcon;
  input [3:0] x;
  begin
    case(x)
      4'h1: rcon=32'h01000000;
      4'h2: rcon=32'h02000000;
      4'h3: rcon=32'h04000000;
      4'h4: rcon=32'h08000000;
      4'h5: rcon=32'h10000000;
      4'h6: rcon=32'h20000000;
      4'h7: rcon=32'h40000000;
      4'h8: rcon=32'h80000000;
      4'h9: rcon=32'h1b000000;
      4'ha: rcon=32'h36000000;
      default: rcon=32'h0;
    endcase
  end
  endfunction
      logic [31:0] w0, w1, w2, w3;
    always_comb begin
        // run computation for w0
        w0 = cur_key[127:96]^subbed^rcon(round);
        w1 =  cur_key[95:64]^w0;
        w2 = cur_key[63:32]^w1;
        w3 = cur_key[31:0]^w2;
        next_key = {w0, w1, w2 , w3};
    end
endmodule


module affine_tf_module(
    input logic [7:0] data,
    output logic [7:0] result
);
    logic [7:0]b;
    logic [7:0]s;

    always_comb begin
        b = data;

        s[0] = b[0]^b[4]^b[5]^b[6]^b[7]^1'b1;
        s[1] = b[0]^b[1]^b[5]^b[6]^b[7]^1'b1;
        s[2] = b[0]^b[1]^b[2]^b[6]^b[7]^1'b0;
        s[3] = b[0]^b[1]^b[2]^b[3]^b[7]^1'b0;
        s[4] = b[0]^b[1]^b[2]^b[3]^b[4]^1'b0;
        s[5] = b[1]^b[2]^b[3]^b[4]^b[5]^1'b1;
        s[6] = b[2]^b[3]^b[4]^b[5]^b[6]^1'b1;
        s[7] = b[3]^b[4]^b[5]^b[6]^b[7]^1'b0;

        result = s;
    end

endmodule

module inv_affine_tf_module(
    input logic [7:0] data,
    output logic [7:0] result
);
    logic [7:0]b;
    logic [7:0]s;

    always_comb begin
        b = data;
        s[0] = b[2]^b[5]^b[7]^1'b1;
        s[1] = b[0]^b[3]^b[6]^1'b0;
        s[2] = b[1]^b[4]^b[7]^1'b1;
        s[3] = b[0]^b[2]^b[5]^1'b0;
        s[4] = b[1]^b[3]^b[6]^1'b0;
        s[5] = b[2]^b[4]^b[7]^1'b0;
        s[6] = b[0]^b[3]^b[5]^1'b0;
        s[7] = b[1]^b[4]^b[6]^1'b0;
        result = s;
    end

endmodule

module isomorphic_module(
    input logic [7:0] data,
    output logic[7:0] result
);
    logic [7:0]a;
    logic [7:0]i;

    always_comb begin
        a = data;
        i[7] = a[7]^a[5];
        i[6] = a[7]^a[6]^a[4]^a[3]^a[2]^a[1];
        i[5] = a[7]^a[5]^a[3]^a[2];
        i[4] = a[7]^a[5]^a[3]^a[2]^a[1];
        i[3] = a[7]^a[6]^a[2]^a[1];
        i[2] = a[7]^a[4]^a[3]^a[2]^a[1];
        i[1] = a[6]^a[4]^a[1];
        i[0] = a[6]^a[1]^a[0];
        result = i;
    end

endmodule

module inv_isomorphic_module(
    input logic [7:0] data,
    output logic[7:0] result
);
    logic [7:0]a;
    logic [7:0]i;

    always_comb begin
        a = data;
        i[7] = a[7]^a[6]^a[5]^a[1];
        i[6] = a[6]^a[2];
        i[5] = a[6]^a[5]^a[1];
        i[4] = a[6]^a[5]^a[4]^a[2]^a[1];
        i[3] = a[5]^a[4]^a[3]^a[2]^a[1];
        i[2] = a[7]^a[4]^a[3]^a[2]^a[1];
        i[1] = a[5]^a[4];
        i[0] = a[6]^a[5]^a[4]^a[2]^a[0];
        result = i;
    end
endmodule

module square_4_module(
    input logic [3:0] data,
    output logic[3:0] result
);
    logic [3:0]q;
    logic [3:0]k;

    always_comb begin
        q = data;
        k[3] = q[3];
        k[2] = q[3]^q[2];
        k[1] = q[2]^q[1];
        k[0] = q[3]^q[1]^q[0];
        result = k;
    end
endmodule

module multiply_lambda_4_module(
    input logic [3:0] data,
    output logic[3:0] result
);
    logic [3:0]q;
    logic [3:0]k;
    always_comb begin
        q = data;
        k[3] = q[2]^q[0];
        k[2] = q[3]^q[2]^q[1]^q[0];
        k[1] = q[3];
        k[0] = q[2];
        result = k;
    end
endmodule

module multiply_4_module(
    input logic [3:0] num1,
    input logic [3:0] num2,
    output logic[3:0] result
);
    logic [1:0] multiply_2_top_out;
    logic [1:0] multiply_2_mid_num1;
    logic [1:0] multiply_2_mid_num2;
    logic [1:0] multiply_2_mid_out;
    logic [1:0] multiply_2_bot_out;
    logic [1:0] multiply_phi_out;
    logic [3:0]q;
    logic [3:0]s;
    logic [3:0]k;

    multiply_2_module multiply_2_top(.num1(q[3:2]), .num2(s[3:2]), .result(multiply_2_top_out));
    multiply_2_module multiply_2_mid(.num1(multiply_2_mid_num1), .num2(multiply_2_mid_num2), .result(multiply_2_mid_out));
    multiply_2_module multiply_2_bot(.num1(q[1:0]), .num2(s[1:0]), .result(multiply_2_bot_out));

    multiply_phi_2_module multiply_phi (.data(multiply_2_top_out), .result(multiply_phi_out));

    always_comb begin
        q = num1;
        s = num2;

        multiply_2_mid_num1 = q[3:2]^q[1:0];
        multiply_2_mid_num2 = s[3:2]^s[1:0];

        k[3:2] = multiply_2_mid_out^multiply_2_bot_out;
        k[1:0] = multiply_2_bot_out^multiply_phi_out;

        result = k;
    end
endmodule

module multiply_2_module(
    input logic [1:0] num1,
    input logic [1:0] num2,
    output logic[1:0] result
);
    logic [1:0]q;
    logic [1:0]s;
    logic [1:0]k;
    always_comb begin
        q = num1;
        s = num2;
        k[1] = (q[1]&s[1])^(q[1]&s[0])^(q[0]&s[1]);
        k[0] = (q[1]&s[1])^(q[0]&s[0]);
        result = k;
    end
endmodule

module multiply_phi_2_module(
    input logic [1:0] data,
    output logic[1:0] result
);
    logic [1:0]q;
    logic [1:0]k;
    always_comb begin
        q = data;
        k[1] = q[1]^q[0];
        k[0] = q[1];

        result = k;
    end
endmodule

module multiply_inv_4_module(
    input logic[3:0] data,
    output logic[3:0] result
);
    logic [3:0]q;
    logic [3:0]q_inv;
    logic  q321;
    logic q320;
    logic q310;
    logic q30;
    logic q21;
    always_comb begin
        q = data;
        q321  = (q[3]&q[2]&q[1]);
        q320 = (q[3]&q[2]&q[0]);
        q310 = (q[3]&q[1]&q[0]);
        q30 = (q[3]&q[0]);
        q21 = (q[2]&q[1]);
        q_inv[3] = q[3]^q321^q30^q[2];
        q_inv[2] = q321^q320^q30^q[2]^q21;
        q_inv[1] = q[3]^q321^q310^q[2]^(q[2]&q[0])^q[1];
        q_inv[0] = q321^q320^(q[3]&q[1])^q310^q30^q[2]^q21^(q[2]&q[1]&q[0])^q[1]^q[0];
        result = q_inv;
    end

endmodule

module mul_inv_module(
    input logic [7:0] data,
    output logic[7:0] result
);
    logic[7:0] isomorphic_out;
    logic[3:0] square_4_out;
    logic[3:0] multiply_lambda_4_out;
    logic[3:0] multiply_4_1_out;
    logic[3:0] multiply_inv_4_out;
    logic[3:0] multiply_4_2_out;
    logic[3:0] multiply_4_3_out;
    logic[7:0] inv_isomorphic_in;

    logic[3:0] xor1;
    logic[3:0] xor2;

    isomorphic_module isomorphic(.data(data), .result(isomorphic_out));
    square_4_module square_4 (.data(isomorphic_out[7:4]), .result(square_4_out));
    multiply_lambda_4_module multiply_lambda_4 (.data(square_4_out), .result(multiply_lambda_4_out));
    multiply_4_module multiply_4_1 (.num1(xor1), .num2(isomorphic_out[3:0]), .result(multiply_4_1_out));
    multiply_inv_4_module multiply_inv_4 (.data(xor2), .result(multiply_inv_4_out));
    multiply_4_module multiply_4_2 (.num1(isomorphic_out[7:4]), .num2(multiply_inv_4_out), .result(multiply_4_2_out));
    multiply_4_module multiply_4_3 (.num1(xor1), .num2(multiply_inv_4_out), .result(multiply_4_3_out));
    inv_isomorphic_module inv_isomorphic(.data(inv_isomorphic_in), .result(result));

    always_comb begin
        xor1 = isomorphic_out[7:4]^isomorphic_out[3:0];
        xor2 = multiply_lambda_4_out^multiply_4_1_out;
        inv_isomorphic_in = {multiply_4_2_out, multiply_4_3_out};

    end
endmodule

module s_compute_module(
    input logic [7:0]  data,
    input logic        decrypt,
    output logic [7:0] result
);
    logic [7:0]inv_aff_out_wire;
    logic [7:0]mul_inv_out_wire;
    logic [7:0]aff_out_wire;

    logic [7:0]post_inv_aff;

    inv_affine_tf_module inv_affine_tf (.data(data), .result(inv_aff_out_wire));
    mul_inv_module mul_inv (.data(post_inv_aff), .result(mul_inv_out_wire));
    affine_tf_module affine_tf (.data(mul_inv_out_wire), .result(aff_out_wire));

    always_comb begin
    	if(decrypt) begin
            post_inv_aff = inv_aff_out_wire;
        end else begin
            post_inv_aff = data;
        end

       	if(decrypt) begin
            result = mul_inv_out_wire;
        end else begin
            result = aff_out_wire;
        end


    end

endmodule

module s_compute_32_module(
    input logic [31:0]  data,
    input logic         decrypt,
    output logic [31:0] result
);

    s_compute_module s_compute_1(.data(data[7:0]), .decrypt(decrypt), .result(result[7:0]));
    s_compute_module s_compute_2(.data(data[15:8]), .decrypt(decrypt), .result(result[15:8]));
    s_compute_module s_compute_3(.data(data[23:16]), .decrypt(decrypt), .result(result[23:16]));
    s_compute_module s_compute_4(.data(data[31:24]), .decrypt(decrypt), .result(result[31:24]));

endmodule

// this module finds the key that comes before cur_key in the fully expanded sequence
module INV_KEY_EXP_module(
    input logic [127:0] cur_key,
    input logic [3:0] round,
    // the output of a rotated w3 input into s_lookup_32
    input logic [31:0] subbed_in,
    // w3 needs to be rotated and input into s_lookup_32  so we can compute w0
    output logic [31:0] w3_out,
    output logic [127:0] prev_key
);
    function automatic [31:0] rcon;
    input [3:0] x;
    begin
      case(x)
        4'h1: rcon=32'h01000000;
        4'h2: rcon=32'h02000000;
        4'h3: rcon=32'h04000000;
        4'h4: rcon=32'h08000000;
        4'h5: rcon=32'h10000000;
        4'h6: rcon=32'h20000000;
        4'h7: rcon=32'h40000000;
        4'h8: rcon=32'h80000000;
        4'h9: rcon=32'h1b000000;
        4'ha: rcon=32'h36000000;
        default: rcon=32'h0;
      endcase
    end
    endfunction

    logic [31:0] w0_prev, w1_prev, w2_prev, w3_prev;
  always_comb begin
      w3_prev = cur_key[31:0]^cur_key[63:32];
      w3_out = w3_prev;
      w2_prev = cur_key[63:32]^cur_key[95:64];
      w1_prev = cur_key[95:64]^cur_key[127:96];
      // if we are in a given round (9), and are passing in the previous round's key (round 10), we need to use
      // rcon(10) to calculate the current round's key
      w0_prev = cur_key[127:96]^subbed_in^rcon(round+1);
      prev_key = {w0_prev, w1_prev, w2_prev , w3_prev};
  end

endmodule

module SUB_BYTES_module #(
parameter N_width = 128
)(
  input logic [N_width-1:0] data,
  input logic [31:0] sub_table,
  output logic [N_width-1:0] result
);
  // Section 5.1.1
  assign result[127:32] = data[127:32];
  assign result[31:0] = sub_table;
endmodule

module SHIFT_ROWS_module #(
parameter N_width = 128
)(
  input logic [N_width-1:0] data,
  output logic [N_width-1:0] result
);
  // Section 5.1.2
  // we need to shift row 1 by 1, row 2 by 2, and row 3 by 3
  // hard code shifts since we will always have the same number of columns
  always_comb begin
    // Row 0: no shift
    result[127:120] = data[127:120];
    result[95:88]   = data[95:88];
    result[63:56]   = data[63:56];
    result[31:24]   = data[31:24];


    // Row 1: cyclic LEFT shift by 1 column
    result[119:112] = data[87:80];
    result[87:80]   = data[55:48];
    result[55:48]   = data[23:16];
    result[23:16]   = data[119:112];

    // Row 2: cyclic LEFT shift by 2 columns

    result[111:104] = data[47:40];
    result[79:72]   = data[15:8];
    result[47:40]   = data[111:104];
    result[15:8]    = data[79:72];

    // Row 3: cyclic LEFT shift by 3 columns (same as right by 1)
    result[103:96]  = data[7:0];
    result[71:64]   = data[103:96];
    result[39:32]   = data[71:64];
    result[7:0]     = data[39:32];

  end
endmodule

module INV_SHIFT_ROWS_module #(
parameter N_width = 128
)(
  input logic [N_width-1:0] data,
  output logic [N_width-1:0] result
);
  // Section 5.3.1
  // we need to shift row 1 by 1, row 2 by 2, and row 3 by 3
  // hard code shifts since we will always have the same number of columns
  always_comb begin
    // Row 0: no shift
    result[127:120] = data[127:120];
    result[95:88]   = data[95:88];
    result[63:56]   = data[63:56];
    result[31:24]   = data[31:24];


    // Row 1: cyclic RIGHT shift by 1 column
    result[119:112] = data[23:16];
    result[87:80]   = data[119:112];
    result[55:48]   = data[87:80];
    result[23:16]   = data[55:48];

    // Row 2: cyclic RIGHT shift by 2 columns

    result[111:104] = data[47:40];
    result[79:72]   = data[15:8];
    result[47:40]   = data[111:104];
    result[15:8]    = data[79:72];

    // Row 3: cyclic RIGHT shift by 3 columns (same as right by 1)
    result[103:96]  = data[71:64];
    result[71:64]   = data[39:32];
    result[39:32]   = data[7:0];
    result[7:0]     = data[103:96];

  end
endmodule

module xtime_module (
  input logic [7:0] data,
  output logic [7:0] result
);
  // Section 4.2.1
  always_comb begin
    if(data & 8'h80) begin
      result = (data << 1) ^ 8'h1b;
    end else begin
      result = (data << 1);
    end
  end
endmodule


module mixer_module (
  input logic [31:0] column,
  input logic        decrypt,
  output logic [31:0] result
);
  logic [7:0] a0;
  logic [7:0] a1;
  logic [7:0] a2;
  logic [7:0] a3;
  logic [7:0] b0;
  logic [7:0] b1;
  logic [7:0] b2;
  logic [7:0] b3;

  // MIXCOLS VARS
  logic [7:0] xor1;
  logic [7:0] xor2;
  logic [7:0] xor3;
  logic [7:0] xor4;
  logic [7:0] xor5;
  logic [7:0] xor6;
  logic [7:0] xor7;
  logic [7:0] xor8;
  logic [7:0] xor9;

  logic [7:0] xtime_top_1_out;
  logic [7:0] xtime_top_2_out;
  logic [7:0] xtime_top_3_out;
  logic [7:0] xtime_top_4_out;

  xtime_module xtime_top_1(.data(xor2), .result(xtime_top_1_out));
  xtime_module xtime_top_2(.data(xor3), .result(xtime_top_2_out));
  xtime_module xtime_top_3(.data(xor4), .result(xtime_top_3_out));
  xtime_module xtime_top_4(.data(xor5), .result(xtime_top_4_out));

  //INVMIXCOLS EXTENSION VARS

  logic [7:0] xor10;
  logic [7:0] xor11;
  logic [7:0] xor12;
  logic [7:0] xor13;
  logic [7:0] xor14;
  logic [7:0] xor15;

  logic [7:0] xtime_bot_1_out;
  logic [7:0] xtime_bot_2_out;
  logic [7:0] xtime_bot_3_out;
  logic [7:0] xtime_bot_4_out;


  xtime_module xtime_bot_1(.data(xor10), .result(xtime_bot_1_out));
  xtime_module xtime_bot_2(.data(xor11), .result(xtime_bot_2_out));
  xtime_module xtime_bot_3(.data(xtime_bot_1_out), .result(xtime_bot_3_out));
  xtime_module xtime_bot_4(.data(xtime_bot_2_out), .result(xtime_bot_4_out));

  always_comb begin

    // MIXCOLS
    a0 = column [31:24];
    a1 = column [23:16];
    a2 = column [15:8];
    a3 = column [7:0];

    xor1 = a0^a1^a2^a3;
    xor2 = a0^a1;
    xor3 = a1^a2;
    xor4 = a2^a3;
    xor5 = a3^a0;
    xor6 = a0^xtime_top_1_out^xor1;
    xor7 = a1^xtime_top_2_out^xor1;
    xor8 = a2^xtime_top_3_out^xor1;
    xor9 = a3^xtime_top_4_out^xor1;

    b0 = xor6;
    b1 = xor7;
    b2 = xor8;
    b3 = xor9;

    //INVMIXCOLS
    xor10 = b0^b2;
    xor11 = b1^b3;
    xor12 = b0^xtime_bot_3_out;
    xor13 = b1^xtime_bot_4_out;
    xor14 = b2^xtime_bot_3_out;
    xor15 = b3^xtime_bot_4_out;

    //assign result based on whether we are encrypting or decrypting
    if(decrypt) begin
        result = {xor12,xor13,xor14,xor15};
    end else begin
        result = {xor6,xor7,xor8,xor9};
    end

  end
endmodule


module MIX_COLUMNS_module #(
parameter N_width = 128
)(
  input logic [N_width-1:0] data,
  input logic decrypt,
  output logic [N_width-1:0] result
);
  // Section 5.1.3
  //instance of the mixer_module for every column
  mixer_module mixer_1(
    .column(data[31:0]),
    .decrypt(decrypt),
    .result(result[31:0])
  );
  mixer_module mixer_2(
    .column(data[63:32]),
    .decrypt(decrypt),
    .result(result[63:32])
  );
  mixer_module mixer_3(
    .column(data[95:64]),
    .decrypt(decrypt),
    .result(result[95:64])
  );
  mixer_module mixer_4(
    .column(data[127:96]),
    .decrypt(decrypt),
    .result(result[127:96])
  );

endmodule

// Chip Design --------------------------------------------------
module AES_128_module # (
  parameter N_width = 128,
  parameter Nb = 4,     // Length of input blk, output blk, and State is 128 bits
  parameter Nk = 4,     // Length of Cipher Key is 128 bits
  parameter Nr = 10     // Number of rounds for 128-bit key is 10
) (
  input  logic       clk, rst, input_enable, sdi, decrypt,
  output logic       valid, sdo, busy,
  output logic [3:0] cur_state,
  output logic [1:0] cur_trans
);

  // State encoding
  typedef enum logic [3:0] {
    LOAD_DATA     = 4'd0,
    LOAD_KEY      = 4'd1,
    ADD_ROUND_KEY = 4'd2,
    KEY_EXP       = 4'd3,
    SUB_BYTES     = 4'd4,
    SHIFT_ROWS    = 4'd5,
    MIX_COLUMNS   = 4'd6,
    INV_KEY_EXP   = 4'd7,
    INV_SHIFT_ROWS = 4'd8,
    INV_SUB_BYTES = 4'd9,
    INV_MIX_COLUMNS = 4'd10,
    IDLE          = 4'd11
  } state_t;

  // Transition encodings for cur_trans
  localparam logic  TRANS_NORMAL   = 1'b0;
  localparam logic  TRANS_SELFLOOP = 1'b1;

  state_t state, next_state;

  logic [3:0]              round_counter;
  logic [7:0]              spi_counter;
  logic [3:0]              iterator; // general purpose register for sending iteration values into modules
  logic [N_width-1:0]      cipher_key_reg, cipher_decrypt_reg;
  logic [N_width-1:0]      round_key_reg, state_reg;
  logic decrypt_key_valid;

  // [ Datapath Submodule Wires ] ---------------------------------
  logic [N_width-1:0] LD_reg_wire;
  logic [N_width-1:0] LK_reg_wire;
  logic [N_width-1:0] ARK_reg_wire;
  logic [N_width-1:0] SB_reg_wire;
  logic [N_width-1:0] SR_reg_wire;
  logic [N_width-1:0] ISR_reg_wire;
  logic [N_width-1:0] MC_reg_wire;
  logic [N_width-1:0] KE_reg_wire;
  logic [N_width-1:0] IKE_reg_wire;
  logic [31:0]        w3_out_wire;
  logic [31:0]        s_compute_in_wire;
  logic [31:0]        s_compute_out_wire;
  logic               s_compute_cntrl_decrypt;
  logic               decrypt_reg;
  // used to prevent LOAD_DATA from proceeding before user has interacted using input_enable
  logic               io_active;


  LOAD_DATA_module     #(.N_width(N_width)) LD_inst  (.sdi(sdi), .data(state_reg),      .result(LD_reg_wire));
  LOAD_KEY_module      #(.N_width(N_width)) LK_inst  (.sdi(sdi), .key(cipher_key_reg),  .result(LK_reg_wire));
  OUTPUT_module                             O_inst   (.data(state_reg), .cs(input_enable), .clk(clk), .sdo(sdo));
  KEY_EXP_module                            KE_inst  (.cur_key(round_key_reg), .subbed(s_compute_out_wire), .round(round_counter), .next_key(KE_reg_wire));
  INV_KEY_EXP_module                        IKE_inst  (.cur_key(round_key_reg), .subbed_in(s_compute_out_wire), .w3_out(w3_out_wire), .round(round_counter), .prev_key(IKE_reg_wire));
  ADD_ROUND_KEY_module #(.N_width(N_width)) ARK_inst (.key(round_key_reg), .data(state_reg), .result(ARK_reg_wire));
  SUB_BYTES_module     #(.N_width(N_width)) SB_inst  (.data(state_reg), .sub_table(s_compute_out_wire),  .result(SB_reg_wire));
  SHIFT_ROWS_module    #(.N_width(N_width)) SR_inst  (.data(state_reg),    .result(SR_reg_wire));
  INV_SHIFT_ROWS_module                     ISR_inst (.data(state_reg),    .result(ISR_reg_wire));
  MIX_COLUMNS_module   #(.N_width(N_width)) MC_inst  (.data(state_reg), .decrypt(decrypt_reg),  .result(MC_reg_wire));
  // this is module is shared to reduce the amount of lookup tables generated
  s_compute_32_module s_compute_32(.data(s_compute_in_wire), .decrypt(s_compute_cntrl_decrypt), .result(s_compute_out_wire));


  // always pipe in the most significant pits from state_reg or round_key_reg
  // round_key_reg bits need to be rotated in accordance with the paper guidelines
  always_comb begin

	if(state == KEY_EXP) begin
	    s_compute_in_wire = {round_key_reg[23:0], round_key_reg[31:24]};
		s_compute_cntrl_decrypt = 1'b0;
	end else if(state == INV_KEY_EXP)begin
	    s_compute_in_wire = {w3_out_wire[23:0], w3_out_wire[31:24]};
		s_compute_cntrl_decrypt = 1'b0;
	end else begin
	    s_compute_in_wire = state_reg[31:0];
	    s_compute_cntrl_decrypt = decrypt_reg;
	end
  end

  // [ Combinational Next-State & Status Logic ] ------------------
  always_comb begin
    next_state = state;
    cur_state  = state;
    cur_trans  = TRANS_NORMAL;

    case (state)
      IDLE: begin
        next_state = LOAD_DATA;
      end

      LOAD_DATA: begin

        // transition to encrypt/decrypt if input enable is de-asserted (high)
        // and we have entered a full piece of data
        if(io_active && input_enable) begin
            if(decrypt && !decrypt_key_valid) begin
                next_state = KEY_EXP;
                cur_trans  = TRANS_NORMAL;
            end else begin
                next_state = ADD_ROUND_KEY;
                cur_trans  = TRANS_SELFLOOP;
            end
        end else if ((spi_counter >= 8'd127)) begin
            next_state = LOAD_KEY;
            cur_trans  = TRANS_NORMAL;
        end else begin
            // self-loop #1
            next_state = LOAD_DATA;
            cur_trans  = TRANS_SELFLOOP;
        end

      end

      LOAD_KEY: begin
        // transition to encrypt/decrypt if input enable is de-asserted (high)
        if(input_enable)begin
          if(decrypt && !decrypt_key_valid) begin
             next_state = KEY_EXP;
             cur_trans  = TRANS_NORMAL;
          end else begin
             next_state = ADD_ROUND_KEY;
             cur_trans  = TRANS_NORMAL;
          end
        end else begin
          next_state = LOAD_KEY;
          cur_trans  = TRANS_SELFLOOP;
        end
      end

      ADD_ROUND_KEY: begin
        if (decrypt_reg) begin
            // decryption transitions
            if (round_counter == 0) begin
              next_state = LOAD_DATA;
              cur_trans  = TRANS_NORMAL;
            end else begin
              next_state = INV_KEY_EXP;
              cur_trans  = TRANS_NORMAL;
            end
        end else begin
            // encryption transitions
            if (round_counter >= Nr) begin
              next_state = LOAD_DATA;
              cur_trans  = TRANS_NORMAL;
            end else begin
              next_state = KEY_EXP;
              cur_trans  = TRANS_NORMAL;
            end
        end

      end

      KEY_EXP: begin
        if(decrypt_reg) begin
            if(iterator < 9) begin
                next_state = KEY_EXP;
                cur_trans  = TRANS_SELFLOOP;
            end else begin
                next_state = ADD_ROUND_KEY;
                cur_trans  = TRANS_NORMAL;
            end
        end else begin
            next_state = SUB_BYTES;
            cur_trans  = TRANS_NORMAL;
        end
      end

      INV_KEY_EXP: begin
          if (round_counter == 9) begin
              next_state = INV_SHIFT_ROWS;
              cur_trans  = TRANS_NORMAL;
          end else begin
              next_state = INV_MIX_COLUMNS;
              cur_trans  = TRANS_NORMAL;
          end
      end

      SUB_BYTES: begin
        if(iterator < 3) begin
            next_state = SUB_BYTES;
            cur_trans  = TRANS_SELFLOOP;
        end else begin
            next_state = SHIFT_ROWS;
            cur_trans  = TRANS_NORMAL;
        end
      end

      INV_SUB_BYTES: begin
        if(iterator < 3) begin
            next_state = INV_SUB_BYTES;
            cur_trans  = TRANS_SELFLOOP;
        end else begin
            next_state = ADD_ROUND_KEY;
            cur_trans  = TRANS_NORMAL;
        end
      end

      SHIFT_ROWS: begin
        // Final round skips MixColumns
        if (round_counter >= Nr) begin
                next_state = ADD_ROUND_KEY;
                cur_trans  = TRANS_NORMAL;
            end else begin
               next_state = MIX_COLUMNS;
               cur_trans  = TRANS_NORMAL;
            end
      end

      INV_SHIFT_ROWS: begin
          next_state = INV_SUB_BYTES;
          cur_trans  = TRANS_NORMAL;
      end

      MIX_COLUMNS: begin
        next_state = ADD_ROUND_KEY;
        cur_trans  = TRANS_NORMAL;
      end

      INV_MIX_COLUMNS: begin
          next_state = INV_SHIFT_ROWS;
          cur_trans  = TRANS_NORMAL;
      end

      default: begin
        next_state = IDLE;
        cur_trans  = TRANS_NORMAL;
      end
    endcase
  end

  // [ Sequential State & Datapath Registers ] --------------------
  always_ff @(posedge clk or negedge rst) begin //
   if (!rst) begin
      state            <= IDLE;
      round_counter    <= '0;
      spi_counter      <= '0;
      cipher_key_reg   <= '0;
      round_key_reg    <= '0;
      decrypt_reg      <= '0;
      state_reg        <= '0;
      valid            <= 1'b0;
      busy             <= 1'b1;
      decrypt_key_valid <= 1'b0;
      iterator    <= '0;
      io_active <= 0;
    end else begin
      state <= next_state;

      case (state)
        IDLE: begin
          round_counter <= '0;
          spi_counter   <= '0;
          state_reg     <= '0;
          round_key_reg <= '0;
          valid         <= 1'b0;
          decrypt_reg   <= 1'b0;
          iterator <= 0; // set iterator to 0 for SUB_BYTES state
          busy <= 1'b1;
        end

        LOAD_DATA: begin
          busy <= 1'b0;
          decrypt_reg <= decrypt;
          if(decrypt && decrypt_key_valid) begin
              round_counter <= 4'd10;
          end else if (decrypt) begin
              round_counter <= 1'b1;
          end else begin
              round_counter <= 1'b0;
          end
          if (!input_enable) begin
            io_active <= 1;
            state_reg <= LD_reg_wire;
            if (spi_counter >= 8'd127) begin
              spi_counter   <= '0;
              if(decrypt_key_valid && decrypt) begin
                  round_key_reg <= cipher_decrypt_reg;
              end else begin
                  round_key_reg <= cipher_key_reg; // loads in the current stored key
              end
              valid <= 1'b0; // lower valid to signal output done
            end else begin
              spi_counter   <= spi_counter + 1'b1;
            end
          end else begin
              if(decrypt_key_valid && decrypt) begin
                  round_key_reg <= cipher_decrypt_reg;
              end else begin
                  round_key_reg <= cipher_key_reg; // loads in the current stored key
              end
              io_active <=0;
          end
        end

        LOAD_KEY: begin
          valid <= 1'b0;
          busy <= 1'b0;
          decrypt_reg <= decrypt;
          if(decrypt && decrypt_key_valid) begin
              round_counter <= 4'd10;
          end else if (decrypt) begin
          // round_counter must start at one for decryption for computation of round 10 key
              round_counter <= 1'b1;
          end else begin
              round_counter <= 1'b0;
          end
          if (!input_enable) begin
            io_active <= 1;
            decrypt_key_valid <= 1'b0; // key has changed, invalidate stored decryption key
            cipher_key_reg <= LK_reg_wire;
            round_key_reg <= LK_reg_wire; // Round 0 key
          end else begin
              io_active <= 0;
          end
        end

        ADD_ROUND_KEY: begin
            valid     <= 1'b0;
            busy <= 1'b1;
            state_reg <= ARK_reg_wire;
          if (!decrypt_reg && (round_counter < Nr)) begin
              round_counter <= round_counter + 1'b1;
          end else if (decrypt_reg && (round_counter != 0)) begin
              round_counter <= round_counter - 1'b1;
          end else begin
            spi_counter <= '0;
            valid       <= 1'b1;
          end
        end

        KEY_EXP: begin
            valid     <= 1'b0;
            busy <= 1'b1;
            round_key_reg    <= KE_reg_wire;
            // decryption requires a start with the last expanded key
            if(decrypt_reg) begin
                if (iterator < 9) begin
                    // recursively compute the last round key value (round 10)
                    iterator <= iterator + 1'b1;
                    round_counter <= round_counter + 1'b1;
                end else begin
                    iterator <= 0; // RESET ITERATOR TO 0
                    cipher_decrypt_reg <= KE_reg_wire;
                    decrypt_key_valid <= 1'b1;
                end
            end
        end

        INV_KEY_EXP: begin
            round_key_reg <= IKE_reg_wire;
        end

        SUB_BYTES: begin
            state_reg <= {SB_reg_wire[95:0], SB_reg_wire[127:96]};
            if (iterator < 3) begin
                iterator <= iterator + 1'b1;
            end else begin
                iterator <= 0; // RESET ITERATOR TO 0
            end
        end

        INV_SUB_BYTES: begin
            state_reg <= {SB_reg_wire[95:0], SB_reg_wire[127:96]};
            if (iterator < 3) begin
                iterator <= iterator + 1'b1;
            end else begin
                iterator <= 0; // RESET ITERATOR TO 0
            end
        end

        SHIFT_ROWS: begin
          state_reg <= SR_reg_wire;
        end

        INV_SHIFT_ROWS: begin
            state_reg <= ISR_reg_wire;
        end

        MIX_COLUMNS: begin
          state_reg <= MC_reg_wire;
        end

        INV_MIX_COLUMNS: begin
            state_reg <= MC_reg_wire;
        end

        default: begin
          round_counter <= '0;
          spi_counter   <= '0;
          valid         <= 1'b0;
        end
      endcase
    end
  end
endmodule

module AES_128_project # (
  parameter N_width = 128,
  parameter Nb = 4,     // Length of input blk, output blk, and State is 128 bits
  parameter Nk = 4,     // Length of Cipher Key is 128 bits
  parameter Nr = 10     // Number of rounds for 128-bit key is 10
) (
  input  wire       clk, rst, decrypt, input_enable, sdi,
  output wire       valid, sdo, busy,
  output wire [3:0] cur_state,
  output wire [1:0] cur_trans,

  // DFT
    input wire     test_mode,
    input wire     scan_en,
    input wire     tdi,
    input wire     tms,
    output wire     tdo,

  // Power and ground
    inout wire     VDD,
    inout wire     VDD_IO,
    inout wire     VSS,
    inout wire     VSS_IO
);
  // Create IO Logic Symbol

  logic       wire_clk, wire_rst, wire_decrypt, wire_input_enable, wire_sdi;
  logic       wire_valid, wire_sdo, wire_busy;
  logic [3:0] wire_cur_state;
  logic [1:0] wire_cur_trans;

  logic     wire_test_mode;
  logic     wire_scan_en;
  logic     wire_tdi;
  logic     wire_tms;
  logic     wire_tdo;

  AES_128_module #(.N_width(N_width), .Nb(Nb), .Nk(Nk), .Nr(Nr)) AES_128_module_inst (
    .clk(wire_clk),
    .rst(wire_rst),
    .decrypt(wire_decrypt),
    .input_enable(wire_input_enable),
    .sdi(wire_sdi),
    .valid(wire_valid),
    .sdo(wire_sdo),
    .busy(wire_busy),
    .cur_state(wire_cur_state),
    .cur_trans(wire_cur_trans)
  );
  // Input Pads - 4 pads
   PDDW1216CDG Pad_IO_clk          (.I(1'b0), .OEN(1'b1), .DS(1'b1), .PE(1'b1), .PAD(clk),          .C(wire_clk),          .IE(1'b1));
   PDDW1216CDG Pad_IO_rst          (.I(1'b0), .OEN(1'b1), .DS(1'b1), .PE(1'b1), .PAD(rst),          .C(wire_rst),          .IE(1'b1));
   PDDW1216CDG Pad_IO_decrypt        (.I(1'b0), .OEN(1'b1), .DS(1'b1), .PE(1'b1), .PAD(decrypt),        .C(wire_decrypt),        .IE(1'b1));
   PDDW1216CDG Pad_IO_input_enable (.I(1'b0), .OEN(1'b1), .DS(1'b1), .PE(1'b1), .PAD(input_enable), .C(wire_input_enable), .IE(1'b1));

   // DFT Pads - 5 pads
   PDDW1216CDG Pad_IO_test_mode (.I(1'b0),       .OEN(1'b1), .DS(1'b1), .PE(1'b1), .PAD(test_mode), .C(wire_test_mode), .IE(1'b1));
   PDDW1216CDG Pad_IO_scan_en   (.I(1'b0),       .OEN(1'b1), .DS(1'b1), .PE(1'b1), .PAD(scan_en),   .C(wire_scan_en),   .IE(1'b1));
   PDDW1216CDG Pad_IO_tdi       (.I(1'b0),       .OEN(1'b1), .DS(1'b1), .PE(1'b1), .PAD(tdi),       .C(wire_tdi),       .IE(1'b1));
   PDDW1216CDG Pad_IO_tms       (.I(1'b0),       .OEN(1'b1), .DS(1'b1), .PE(1'b1), .PAD(tms),       .C(wire_tms),       .IE(1'b1));
   PDDW1216CDG Pad_IO_tdo       (.I(wire_tdo),   .OEN(1'b0), .DS(1'b1), .PE(1'b1), .PAD(tdo),       .C(),               .IE(1'b0));

   // IO Power Pads - 2 pads
   PVDD2CDG Pad_VDD_IO(VDD_IO);
   PVSS2CDG Pad_VSS_IO(VSS_IO);

   // Core Power Pads (use positional connection style) - 2 pads
   PVDD1CDG Pad_VDD(.VDD(VDD));
   PVSS3CDG Pad_VSS(.VSS(VSS));

   // Single-Bit Inputs ----------------------------------------------------------------------------------------
   PDDW1216CDG Pad_IO_sdi( .I(1'b0), .DS(1'b0),.OEN(1'b1),.PAD(sdi),.C(wire_sdi),.PE(1'b0),.IE(1'b1) );

   // Single-Bit Outputs ---------------------------------------------------------------------------------------
   PDDW1216CDG Pad_IO_valid  (.I(wire_valid),   .OEN(1'b0), .DS(1'b1), .PE(1'b1), .PAD(valid), .C(), .IE(1'b0));
   PDDW1216CDG Pad_IO_sdo    (.I(wire_sdo),     .OEN(1'b0), .DS(1'b1), .PE(1'b1), .PAD(sdo),   .C(), .IE(1'b0));
   PDDW1216CDG Pad_IO_busy   (.I(wire_busy),    .OEN(1'b0), .DS(1'b1), .PE(1'b1), .PAD(busy),  .C(), .IE(1'b0));

   // Multi-Bit Outputs ---------------------------------------------------------------------------------------
   // Output Pads out - 4 pads
   genvar     i;

   generate
      for (i = 0; i < 4; i++) begin : gen_output_cur_state
        PDDW1216CDG Pad_IO_cur_state (
        .I(wire_cur_state[i]), .OEN(1'b0), .DS(1'b1), .PE(1'b1),
        .PAD(cur_state[i]),
        .C(), .IE(1'b0)
        );
      end
   endgenerate

   generate
      for (i = 0; i < 2; i++) begin : gen_output_cur_trans
        PDDW1216CDG Pad_IO_cur_trans (
        .I(wire_cur_trans[i]), .OEN(1'b0), .DS(1'b1), .PE(1'b1),
        .PAD(cur_trans[i]),
        .C(), .IE(1'b0)
        );
      end
   endgenerate

   // We infact did not use all our pads
   PDDW1216CDG Pad_IO_blank_0      (.I(1'b0), .OEN(1'b0), .DS(1'b0), .PE(1'b0), .PAD(), .C(), .IE(1'b0));
   PDDW1216CDG Pad_IO_blank_1      (.I(1'b0), .OEN(1'b0), .DS(1'b0), .PE(1'b0), .PAD(), .C(), .IE(1'b0));
   PDDW1216CDG Pad_IO_blank_2      (.I(1'b0), .OEN(1'b0), .DS(1'b0), .PE(1'b0), .PAD(), .C(), .IE(1'b0));
   PDDW1216CDG Pad_IO_blank_3      (.I(1'b0), .OEN(1'b0), .DS(1'b0), .PE(1'b0), .PAD(), .C(), .IE(1'b0));
   PDDW1216CDG Pad_IO_blank_4      (.I(1'b0), .OEN(1'b0), .DS(1'b0), .PE(1'b0), .PAD(), .C(), .IE(1'b0));
   PDDW1216CDG Pad_IO_blank_5      (.I(1'b0), .OEN(1'b0), .DS(1'b0), .PE(1'b0), .PAD(), .C(), .IE(1'b0));
   PDDW1216CDG Pad_IO_blank_6      (.I(1'b0), .OEN(1'b0), .DS(1'b0), .PE(1'b0), .PAD(), .C(), .IE(1'b0));
   PDDW1216CDG Pad_IO_blank_7      (.I(1'b0), .OEN(1'b0), .DS(1'b0), .PE(1'b0), .PAD(), .C(), .IE(1'b0));
   PDDW1216CDG Pad_IO_blank_8      (.I(1'b0), .OEN(1'b0), .DS(1'b0), .PE(1'b0), .PAD(), .C(), .IE(1'b0));

endmodule
