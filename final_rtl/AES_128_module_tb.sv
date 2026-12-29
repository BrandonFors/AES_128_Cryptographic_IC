`timescale 1ns/1ps

module AES_128_module_driver;
  // FIPS-197 Appendix C.1 result.
  logic [127:0] PLAINTEXT = 128'h00112233445566778899aabbccddeeff;
  logic [127:0] KEY       = 128'h000102030405060708090a0b0c0d0e0f;
  logic [127:0] EXPECTED  = 128'h69c4e0d86a7b0430d8cdb78070b4c55a;
  logic [127:0] EXPECTED_PREV = 0;



  logic clk = 0, rst = 0, start = 0, input_enable = 0, sdi = 0, sel = 0, decrypt = 0;
  logic valid, sdo;
  logic [3:0] cur_state;
  logic [1:0] cur_trans;
  logic [127:0] result;
  logic busy;


  AES_128_module dut (.*);

  // to fully resemble similar SPI behavior, functions must end with POSEDGE
  task automatic chip_rst();
    // Reset
    #2
    rst = 0;
    #2
    rst = 1;
    decrypt = 0;
    // pulse a byte
    for (int i = 7; i >= 0; i--) begin
        @(negedge clk);
        @(posedge clk);
    end
  endtask

  task automatic spi_io_key(input logic decrypt_in);
      #2
      input_enable = 0;
      decrypt = decrypt_in;
      // 128 data bits, MSB first
      for (int i = 127; i >= 0; i--) begin
        @(negedge clk);
        sdi = PLAINTEXT[i];
        @(posedge clk);
        result[i] = sdo;
      end
      // 128 key bits, MSB first
      for (int i = 127; i >= 0; i--) begin
        @(negedge clk);
        sdi = KEY[i];
        @(posedge clk);
      end

      #2
      input_enable = 1;
  endtask

  task automatic spi_io_no_key(input logic decrypt_in);
      #2
      input_enable = 0;
      decrypt = decrypt_in;
      // 128 data bits, MSB first
      for (int i = 127; i >= 0; i--) begin
        @(negedge clk);
        sdi = PLAINTEXT[i];
        @(posedge clk);
        result[i] = sdo;
      end
      #2
      input_enable = 1;
  endtask


  task automatic wait_for_valid(); // waits for posedge of valid (interrupt)
      while (valid !== 4'd0) begin // wait for OUTPUT
          for (int i = 7; i >= 0; i--) begin
              @(negedge clk);
              @(posedge clk);
          end
      end
    while (valid !== 4'd1) begin // wait for OUTPUT
        for (int i = 7; i >= 0; i--) begin
            @(negedge clk);
            @(posedge clk);
        end
    end
  endtask

  task automatic print_results();
      $display("Expected: %032h", EXPECTED_PREV);
      $display("Got     : %032h", result);
      if (result === EXPECTED_PREV) $display("PASS");
      else                     $display("FAIL");
  endtask

  always #5 clk = ~clk;

  initial begin
    //spi initialization
    @(posedge clk);
    input_enable = 1;
    sdi = 1;

    // ONE ENCRYPTION ONE DECRYPTION
    chip_rst();
    // IDLE -> LOAD_DATA
    spi_io_key(0);

    wait_for_valid();

    EXPECTED_PREV = EXPECTED;
    PLAINTEXT = 128'h69c4e0d86a7b0430d8cdb78070b4c55a;
    KEY       = 128'h000102030405060708090a0b0c0d0e0f;
    EXPECTED  = 128'h00112233445566778899aabbccddeeff;

    spi_io_no_key(1);

    print_results();
    EXPECTED_PREV = EXPECTED;

    wait_for_valid();

    spi_io_no_key(0);

    print_results();

    EXPECTED_PREV = EXPECTED;
    PLAINTEXT = 128'h3243f6a8885a308d313198a2e0370734;
    KEY       = 128'h2b7e151628aed2a6abf7158809cf4f3c;
    EXPECTED  = 128'h3925841d02dc09fbdc118597196a0b32;


    // ********************* THREE ENCRYPTION, TWO DECRYPTION CYCLES
    chip_rst();
    // IDLE -> LOAD_DATA
    spi_io_key(0);

    wait_for_valid();
    EXPECTED_PREV = EXPECTED;
    PLAINTEXT = 128'h3243f6a8885a308d313198a2e0370734;
    EXPECTED  = 128'h3925841d02dc09fbdc118597196a0b32;

    spi_io_no_key(0);

    print_results();

    wait_for_valid();
    EXPECTED_PREV = EXPECTED;
    PLAINTEXT = 128'hf1f26169725448c051b9472f82055ccb;
    EXPECTED  = 128'h857ddd1e9037dc49e1b86ee3298484a9;
    spi_io_no_key(0);

    print_results();
    EXPECTED_PREV = EXPECTED;
    PLAINTEXT = 128'h3925841d02dc09fbdc118597196a0b32;
    EXPECTED  = 128'h3243f6a8885a308d313198a2e0370734;

    wait_for_valid();

    spi_io_no_key(1);

    print_results();
    EXPECTED_PREV = EXPECTED;
    PLAINTEXT = 128'h857ddd1e9037dc49e1b86ee3298484a9;
    EXPECTED  = 128'hf1f26169725448c051b9472f82055ccb;

    wait_for_valid();

    spi_io_no_key(1);

    print_results();
    EXPECTED_PREV = EXPECTED;

    wait_for_valid();

    spi_io_no_key(1);

    print_results();

    // ENCRYPTION
    PLAINTEXT = 128'h5468617473206D79204B756E67204675;
    KEY       = 128'h5468617473206D79204B756E67204675;
    EXPECTED  = 128'hfe4d306a177d577d2a68d16fa2aacf9d;

    chip_rst();

    spi_io_key(0);

    wait_for_valid();
    EXPECTED_PREV = EXPECTED;

    spi_io_no_key(0);

    print_results();

    // CHANGE KEY, NO RESET

    PLAINTEXT = 128'h3243f6a8885a308d313198a2e0370734;
    KEY       = 128'h2b7e151628aed2a6abf7158809cf4f3c;
    EXPECTED  = 128'h3925841d02dc09fbdc118597196a0b32;
    chip_rst();

    spi_io_key(0);

    wait_for_valid();
    EXPECTED_PREV = EXPECTED;
    PLAINTEXT = 128'h00000000000000000000000000000000;
    KEY       = 128'h11111111111111111111111111111111;
    EXPECTED  = 128'he0d541314e00102d6dfca8bc007b6c8a;
    spi_io_key(0);
    print_results();
    wait_for_valid();
    EXPECTED_PREV = EXPECTED;
    PLAINTEXT = 128'h11111111111111111111111111111111;
    KEY       = 128'h00000000000000000000000000000000;
    EXPECTED  = 128'hffa3c7ed04710b98067dae6815e2751f;
    spi_io_key(0);
    print_results();
    wait_for_valid();
    EXPECTED_PREV = EXPECTED;
    PLAINTEXT = 128'h3d7b857b985e3971f65386fb15c46080;
    EXPECTED  = 128'h97a067bae6e565658b6cbeff5f06cf87;
    spi_io_no_key(0);
    print_results();
    wait_for_valid();
    EXPECTED_PREV = EXPECTED;
    PLAINTEXT = 128'h4cb10939fabec68dff0f7a4db4f24c9e;
    EXPECTED  = 128'h1246cda6c01bf368c60a1b7183b22f29;
    spi_io_no_key(0);
    print_results();
    wait_for_valid();


    // EARLY EXIT IN LOAD_DATA, should proceed with encryption/decryption
    // no need to check output here, just want to make sure valid is deasserted
    PLAINTEXT = 128'hcda9521c5372c9c3786e70ce7b9fff56;
    KEY       = 128'hb0e39b2e17f510d8a46402c857388a05;
    EXPECTED  = 128'h1066789bf0d4cf229c394ada120d0574;
    chip_rst();
    spi_io_key(0);
    wait_for_valid();

    PLAINTEXT = 128'h033c7d2e56b7c714b35d6d068f088bde;
    EXPECTED  = 128'h6f8bd31ec40b93ca3b060f581b382edb;

    #2
    input_enable = 0;
    decrypt = 0;
    // 128 data bits, MSB first
    for (int i = 63; i >= 0; i--) begin
      @(negedge clk);
      sdi = PLAINTEXT[i];
      @(posedge clk);
      result[i] = sdo;
    end
    #2
    input_enable = 1;

    wait_for_valid();

    #2
    input_enable = 0;
    decrypt = 1;
    // 128 data bits, MSB first
    for (int i = 63; i >= 0; i--) begin
      @(negedge clk);
      sdi = PLAINTEXT[i];
      @(posedge clk);
      result[i] = sdo;
    end
    #2
    input_enable = 1;

    wait_for_valid();

    spi_io_no_key(0);

    $finish;



    @(negedge clk)
    // Reset
    #22 rst = 1;

    @(negedge clk) start = 1;
    @(negedge clk) start = 0;
    input_enable = 1;
    @(negedge clk);

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // 128 key bits (sel=0), MSB first
    sel = 0;
    for (int i = 127; i >= 0; i--) begin
      sdi = KEY[i];
      @(negedge clk);
    end

    // Encryption runs; drop input_enable so OUTPUT returns to IDLE
    input_enable = 0;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");

    @(negedge clk)
    start = 1;

    @(negedge clk) start = 0;
    input_enable = 1;
    @(negedge clk);

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // Encryption runs; keep input_enable so OUTPUT returns to INPUT
    input_enable = 1;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");

    @(negedge clk);
    PLAINTEXT = 128'h810c62fc1ed10be75e9ada01b49fb7f8;
    EXPECTED  = 128'h04b9421c2eb6b1e5314386e42d14c462;

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // Encryption runs; keep input_enable so OUTPUT returns to INPUT
    input_enable = 1;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");

    @(negedge clk);
    PLAINTEXT = 128'h2549b3dc7c5279a9ded542d4a61256d1;
    EXPECTED  = 128'h5e702073c8b9031eb832dced57a30cae;
    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // Encryption runs; drop input_enable so OUTPUT returns to IDLE
    input_enable = 0;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");


    @(negedge clk)
    rst = 0;
    PLAINTEXT = 128'h69b0cdab47a87ea400ef948663977ad0;
    KEY       = 128'h9310ecdebd3093e94d545137958b71dd;
    EXPECTED  = 128'h1ab9c5f77320258dd8dca439fbba4826;

    @(negedge clk)
    // Reset
    #22 rst = 1;

    @(negedge clk) start = 1;
    @(negedge clk) start = 0;
    input_enable = 1;
    @(negedge clk);

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // 128 key bits (sel=0), MSB first
    sel = 0;
    for (int i = 127; i >= 0; i--) begin
      sdi = KEY[i];
      @(negedge clk);
    end

    // Encryption runs; drop input_enable so OUTPUT returns to IDLE
    input_enable = 0;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");

    @(negedge clk)
    rst = 0;
    PLAINTEXT = 128'h8c6dea1cb43477978a352d2090d7514b;
    KEY       = 128'h0fa31e0dcf456f31292ef3f4607f3f05;
    EXPECTED  = 128'hdabdf0f3b5565ae32f47f2a053eafea1;

    @(negedge clk)
    // Reset
    #22 rst = 1;

    @(negedge clk) start = 1;
    @(negedge clk) start = 0;
    input_enable = 1;
    @(negedge clk);

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // 128 key bits (sel=0), MSB first
    sel = 0;
    for (int i = 127; i >= 0; i--) begin
      sdi = KEY[i];
      @(negedge clk);
    end

    // Encryption runs; drop input_enable so OUTPUT returns to IDLE
    input_enable = 0;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");

    @(negedge clk)
    start = 1;
    PLAINTEXT = 128'ha41e5cff50b60b2c03c26c7cdd881586;
    EXPECTED  = 128'h292bace2c7bb3bf2b908472418418da2;
    @(negedge clk) start = 0;
    input_enable = 1;
    @(negedge clk);

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // Encryption runs; keep input_enable so OUTPUT returns to INPUT
    input_enable = 1;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");

    @(negedge clk);
    PLAINTEXT = 128'h91b0ef38b3bf9d1cabb1450884baa30b;
    EXPECTED  = 128'hedd02aa113f24dd316c8295d6cf4ba4f;

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // Encryption runs; keep input_enable so OUTPUT returns to INPUT
    input_enable = 1;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");

    @(negedge clk);
    PLAINTEXT = 128'h57f2722bd4f0bf0c88e9de2d872d9005;
    EXPECTED  = 128'h8965048f2aac32ed0e98c16f0f4002c6;

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // Encryption runs; keep input_enable so OUTPUT returns to INPUT
    input_enable = 1;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");

    @(negedge clk);
    PLAINTEXT = 128'hfa2c598280d9ddc99125fe6d3b01039b;
    EXPECTED  = 128'hc8c3a1455452432a8a54e3812452f63f;

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // Encryption runs; keep input_enable so OUTPUT returns to INPUT
    input_enable = 1;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");

    @(negedge clk);
    PLAINTEXT = 128'h473f1304d3125dc1033524587c479b1a;
    EXPECTED  = 128'hefc6eeac9a7658411c3df9b873679777;
    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // Encryption runs; drop input_enable so OUTPUT returns to IDLE
    input_enable = 0;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");

    @(negedge clk)
    rst = 0;
    PLAINTEXT = 128'h574d39882e5cea2dca9256805bbae333;
    KEY       = 128'h0d69cb3834c1e6e22a845c1f8b357a5d;
    EXPECTED  = 128'h21e2180ff43cf13c85567b06ca358a33;

    @(negedge clk)
    // Reset
    #22 rst = 1;

    @(negedge clk) start = 1;
    @(negedge clk) start = 0;
    input_enable = 1;
    @(negedge clk);

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // 128 key bits (sel=0), MSB first
    sel = 0;
    for (int i = 127; i >= 0; i--) begin
      sdi = KEY[i];
      @(negedge clk);
    end

    // Encryption runs; drop input_enable so OUTPUT returns to IDLE
    input_enable = 0;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");


    @(negedge clk)
    rst = 0;
    PLAINTEXT = 128'h11111144ffffffc78e11fcdc72390f2e;
    KEY       = 128'hEEEEEEBB0000003871EE03238DC6F0D1;
    EXPECTED  = 128'hdf61f178cb6a3a7f8e1a14706b5eb000;

    @(negedge clk)
    // Reset
    #22 rst = 1;

    @(negedge clk) start = 1;
    @(negedge clk) start = 0;
    input_enable = 1;
    @(negedge clk);

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // 128 key bits (sel=0), MSB first
    sel = 0;
    for (int i = 127; i >= 0; i--) begin
      sdi = KEY[i];
      @(negedge clk);
    end

    // Encryption runs; drop input_enable so OUTPUT returns to IDLE
    input_enable = 0;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");


    @(negedge clk)
    rst = 0;
    PLAINTEXT = 128'h11111144ffffffc73cffa5373f2d0216;
    KEY       = 128'hEEEEEEBB00000038C3005AC8C0D2FDE9;
    EXPECTED  = 128'habe3bc641c7002c0d65221255441b69e;

    @(negedge clk)
    // Reset
    #22 rst = 1;

    @(negedge clk) start = 1;
    @(negedge clk) start = 0;
    input_enable = 1;
    @(negedge clk);

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // 128 key bits (sel=0), MSB first
    sel = 0;
    for (int i = 127; i >= 0; i--) begin
      sdi = KEY[i];
      @(negedge clk);
    end

    // Encryption runs; drop input_enable so OUTPUT returns to IDLE
    input_enable = 0;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");

    @(negedge clk)
    rst = 0;
    PLAINTEXT = 128'h32cf6df814d5641f6920f5ccb9432d31;
    KEY       = 128'hCD309207EB2A9BE096DF0A3346BCD2CE;
    EXPECTED  = 128'hc4f36ec8e48964ad729bc7524adc44e7;

    @(negedge clk)
    // Reset
    #22 rst = 1;

    @(negedge clk) start = 1;
    @(negedge clk) start = 0;
    input_enable = 1;
    @(negedge clk);

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // 128 key bits (sel=0), MSB first
    sel = 0;
    for (int i = 127; i >= 0; i--) begin
      sdi = KEY[i];
      @(negedge clk);
    end

    // Encryption runs; drop input_enable so OUTPUT returns to IDLE
    input_enable = 0;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");

    @(negedge clk)
    rst = 0;
    PLAINTEXT = 128'h11c7d605edc709132945dd0e0bd5bd37;
    KEY       = 128'hEE3829FA1238F6ECD6BA22F1F42A42C8;
    EXPECTED  = 128'h3142d74240365f58de24c0d524e5d05c;

    @(negedge clk)
    // Reset
    #22 rst = 1;

    @(negedge clk) start = 1;
    @(negedge clk) start = 0;
    input_enable = 1;
    @(negedge clk);

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // 128 key bits (sel=0), MSB first
    sel = 0;
    for (int i = 127; i >= 0; i--) begin
      sdi = KEY[i];
      @(negedge clk);
    end

    // Encryption runs; drop input_enable so OUTPUT returns to IDLE
    input_enable = 0;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");


    @(negedge clk)
    rst = 0;
    PLAINTEXT = 128'h7051afc2fecfc21bc0dc359ebb85bfbe;
    KEY       = 128'h8FAE503D01303DE43F23CA61447A4041;
    EXPECTED  = 128'h6783f73fc68bd79776d0ffbbdad7be6d;

    @(negedge clk)
    // Reset
    #22 rst = 1;

    @(negedge clk) start = 1;
    @(negedge clk) start = 0;
    input_enable = 1;
    @(negedge clk);

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // 128 key bits (sel=0), MSB first
    sel = 0;
    for (int i = 127; i >= 0; i--) begin
      sdi = KEY[i];
      @(negedge clk);
    end

    // Encryption runs; drop input_enable so OUTPUT returns to IDLE
    input_enable = 0;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");


    @(negedge clk)
    rst = 0;
    PLAINTEXT = 128'h1dae1848b79df74f00c95597e8d79ad6;
    KEY       = 128'hE251E7B7486208B0FF36AA6817286529;
    EXPECTED  = 128'haaa1cd42f26fd943ec1185019b69b559;

    @(negedge clk)
    // Reset
    #22 rst = 1;

    @(negedge clk) start = 1;
    @(negedge clk) start = 0;
    input_enable = 1;
    @(negedge clk);

    // 128 data bits (sel=1), MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      sdi = PLAINTEXT[i];
      @(negedge clk);
    end

    // 128 key bits (sel=0), MSB first
    sel = 0;
    for (int i = 127; i >= 0; i--) begin
      sdi = KEY[i];
      @(negedge clk);
    end

    // Encryption runs; drop input_enable so OUTPUT returns to IDLE
    input_enable = 0;
    while (cur_state !== 4'd9) @(negedge clk);   // wait for OUTPUT

    // Read 128 bits from sdo, MSB first
    sel = 1;
    for (int i = 127; i >= 0; i--) begin
      @(posedge clk); #1;
      result[i] = sdo;
    end
    sel = 0;

    $display("Expected: %032h", EXPECTED);
    $display("Got     : %032h", result);
    if (result === EXPECTED) $display("PASS");
    else                     $display("FAIL");

    $finish;
  end


  initial begin
    #1_000_000 $display("FAIL: timeout");
    $finish;
  end



endmodule
