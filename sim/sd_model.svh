// SDHC SPI fixture for run_tn20_sd.ps1. All frames checked at the pins.
// CRC values from binascii.crc_hqx(data, 0). Fixed CSD represents 32 GiB.
  logic [1:0] sd_complete;
  task automatic sd_expect(input logic [47:0] frame);
    logic [47:0] actual;
    @(negedge sd_cs_n);
    for (int i = 47; i >= 0; i--) begin
      @(posedge sd_clock);
      actual[i] = sd_mosi;
      if (sd_cs_n) $fatal(1, "FAIL short command");
    end
    if (actual !== frame) $fatal(1, "FAIL command %h expected %h", actual, frame);
    @(negedge sd_clock);
  endtask

  task automatic sd_byte(input logic [7:0] value);
    for (int i = 7; i >= 0; i--) begin
      sd_miso = value[i];
      @(posedge sd_clock);
      if (sd_cs_n || !sd_mosi) $fatal(1, "FAIL SPI read framing");
      @(negedge sd_clock);
    end
    sd_miso = 1'b1;
  endtask

  initial begin
    sd_miso = 1'b1;
    sd_complete = 2'd0;
    @(negedge reset);
    // Second boot corrupts one CRC bit on LBA 0.
    for (int fault = 0; fault < 2; fault++) begin
      repeat (80) begin
        @(posedge sd_clock);
        if (!sd_cs_n || !sd_mosi) $fatal(1, "FAIL SD power clocks");
      end
      sd_expect(48'h4000_0000_0095);
      sd_byte(8'hFF);
      sd_byte(8'd1);
      sd_expect(48'h4800_0001_AA87);
      sd_byte(8'd1);
      repeat (2) sd_byte(8'd0);
      sd_byte(8'd1);
      sd_byte(8'hAA);
      for (int i = 1; i >= 0; i--) begin
        sd_expect(48'h7700_0000_00FF);
        sd_byte(8'd1);
        sd_expect(48'h6940_0000_00FF);
        sd_byte(i[7:0]);
      end
      sd_expect(48'h7A00_0000_00FF);
      sd_byte(8'd0);
      sd_byte(8'hC0);
      repeat (3) sd_byte(8'd0);
      sd_expect(48'h4900_0000_00FF);
      sd_byte(8'd0);
      sd_byte(8'hFE);
      sd_byte(8'h40);
      repeat (7) sd_byte(8'd0);
      repeat (2) sd_byte(8'hFF);
      repeat (6) sd_byte(8'd0);
      sd_byte(8'hBD);
      sd_byte(8'h16);
      for (int i = 0; i < (fault == 0 ? 3 : 1); i++) begin
        sd_expect({8'h51, 31'd0, i[0], 8'hFF});
        sd_byte(8'd0);
        sd_byte(8'hFF);
        sd_byte(8'hFE);
        repeat (512) sd_byte({7'd0, i[0]});
        sd_byte(i[0] ? 8'hE3 : 8'd0);
        sd_byte(i[0] ? 8'hAE : {7'd0, fault[0]});
      end
      @(posedge sd_cs_n);
      sd_complete = sd_complete + 2'd1;
    end
  end
