// lsn_core_tb.v — منضدة اختبار لنواة معالج لسن.
`timescale 1ns/1ps
module lsn_core_tb;

  reg        clk   = 0;
  reg        reset = 1;
  reg  [7:0] io_in = 0;
  wire [7:0] creg;
  wire [7:0] acc;
  wire [11:0] pc;
  wire halted;
  wire [7:0] io_out;

  lsn_core dut (
    .clk(clk), .reset(reset),
    .creg(creg), .acc(acc), .pc(pc), .halted(halted),
    .io_in(io_in), .io_out(io_out)
  );

  always #5 clk = ~clk;  // دورة ساعة 10ns

  initial begin
    $dumpfile("lsn_core.vcd");
    $dumpvars(0, lsn_core_tb);

    #12 reset = 0;

    // انتظر حتى يكتمل البرنامج
    wait (halted == 1'b1);

    $display("==============================");
    $display("PC=%0d CREG=%0d halted=%0b", pc, creg, halted);
    $display("DMEM[10] (جذر سلطان)  = %0d  (متوقع 2)", dut.dmem[10]);
    $display("DMEM[11] (معنى سلطان) = %0d  (متوقع 3)", dut.dmem[11]);
    $display("==============================");

    if (dut.dmem[10] == 8'd2 && dut.dmem[11] == 8'd3)
      $display("TEST PASS: الاشتقاق والمعنى نُفِّذا في العتاد بنجاح");
    else
      $display("TEST FAIL");

    $finish;
  end

endmodule
