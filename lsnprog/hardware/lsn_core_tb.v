// lsn_core_tb.v — منضدة اختبار لنواة معالج لسن العصبية.
`timescale 1ns/1ps
module lsn_core_tb;

  reg        clk   = 0;
  reg        reset = 1;
  reg  [7:0] io_in = 0;
  wire [7:0] creg;
  wire [7:0] acc;
  wire [7:0] ctx;
  wire [11:0] pc;
  wire halted;
  wire [7:0] io_out;

  lsn_core dut (
    .clk(clk), .reset(reset),
    .creg(creg), .acc(acc), .ctx(ctx), .pc(pc), .halted(halted),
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
    $display("PC=%0d CREG=%0d (متوقع 2=ريح) halted=%0b", pc, creg, halted);
    $display("DMEM[1] روح = %0d (متوقع 0 بعد الانتقال)", dut.dmem[1]);
    $display("DMEM[2] ريح = %0d (متوقع 1: التنشيط انتقل)", dut.dmem[2]);
    $display("==============================");

    if (creg == 8'd2 && dut.dmem[2] == 8'd1)
      $display("TEST PASS: البدائيات العصبية (تفعيل/تعلّم/انتشار/استعلام) عملت في العتاد");
    else
      $display("TEST FAIL");

    $finish;
  end

endmodule
