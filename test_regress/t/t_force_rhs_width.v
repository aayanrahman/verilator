// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv, expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got='h%x exp='h%x\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0)
// verilog_format: on

module sub (
    input logic clk,
    output logic q,
    output logic r
);
  logic s;
  always @(posedge clk) s <= ~s;
  assign q = s;
  assign r = ~s;
endmodule

module t;
  logic clk = 0;
  logic q, r;
  sub u (
      .clk,
      .q,
      .r
  );
  always #5 clk = ~clk;

  // One signal per side of each storage type boundary (CData, SData, IData, QData, VlWide)
  logic [7:0] v8 = '0;
  logic [8:0] v9 = '0;
  logic [15:0] v16 = '0;
  logic [16:0] v17 = '0;
  logic [31:0] v32 = '0;
  logic [32:0] v33 = '0;
  logic [63:0] v64 = '0;
  logic [64:0] v65 = '0;

  // RHS storage narrower than the forced signal
  logic [31:0] sel32 = '0;
  logic [63:0] sel64 = '0;
  logic [99:0] sel100 = '0;
  logic [15:0] arr[2];

  // Unsized RHS
  int i32 = 0;

  // Wide RHS, later trimmed to 64 bits or less. Two of them, as VlWide<3> is only 4-byte aligned,
  // so at least one is misaligned for a QData read.
  logic [95:0] trim_a = '0;
  logic [95:0] trim_b = '0;

  initial begin
    arr[0] = '0;
    arr[1] = '0;

    force u.s = 1'b1;
    force u.q = 1'b0;
    force u.r = 1'b1;

    force v8 = 8'h81;
    force v9 = 9'h101;
    force v16 = 16'h8001;
    force v17 = 17'h1_0001;
    force v32 = 32'h8000_0001;
    force v33 = 33'h1_0000_0001;
    force v64 = 64'h8000_0000_0000_0001;
    force v65 = 65'h1_0000_0000_0000_0001;

    force sel32[31] = 1'b1;
    force sel32[20:12] = 9'h1a5;
    force sel64[63:56] = 8'hc3;
    force sel64[40:8] = 33'h1_2345_6789;
    force sel100[99] = 1'b1;
    force sel100[70:54] = 17'h1_5a5a;
    force sel100[40:1] = 40'h89_abcd_ef01;
    force arr[1][15] = 1'b1;
    force arr[1][9:1] = 9'h155;

    force i32 = 1;

    force trim_a = 96'h01234567_89abcdef_fedcba98;
    force trim_b = 96'h76543210_fedcba98_89abcdef;
    #20;
    `checkh(q, 1'b0);
    `checkh(r, 1'b1);
    `checkh(u.s, 1'b1);
    `checkh(v8, 8'h81);
    `checkh(v9, 9'h101);
    `checkh(v16, 16'h8001);
    `checkh(v17, 17'h1_0001);
    `checkh(v32, 32'h8000_0001);
    `checkh(v33, 33'h1_0000_0001);
    `checkh(v64, 64'h8000_0000_0000_0001);
    `checkh(v65, 65'h1_0000_0000_0000_0001);
    `checkh(sel32, 32'h801a_5000);
    `checkh(sel64, 64'hc300_0123_4567_8900);
    `checkh(sel100, (100'h1 << 99) | (100'h1_5a5a << 54) | (100'h89_abcd_ef01 << 1));
    `checkh(arr[0], 16'h0);
    `checkh(arr[1], 16'h82aa);
    `checkh(i32, 1);
    `checkh(trim_a, 96'h01234567_89abcdef_fedcba98);
    `checkh(trim_b, 96'h76543210_fedcba98_89abcdef);

    // Overlap the upper bits, leaving part of the earlier RHS active
    force v16[15:4] = 12'h0;
    force v32[31:12] = 20'h0;
    force v64[63:8] = 56'h0;
    force trim_a[95:40] = 56'h0;
    force trim_b[95:40] = 56'h0;
    release u.q;
    #20;
    `checkh(q, 1'b1);
    `checkh(v16, 16'h1);
    `checkh(v32, 32'h1);
    `checkh(v64, 64'h1);
    `checkh(trim_a, 96'hef_fedcba98);
    `checkh(trim_b, 96'h98_89abcdef);

    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
