// lsn_core.v — نواة معالج لسن الأصلية (تتحدث مع العتاد مباشرة).
//
// ISA ثابتة العرض: 16 بت = [opcode 4][operand 12].
// دورة التنفيذ: Fetch (جلب) → Decode (فكّ) → Execute (تنفيذ)، بلا وسيط برمجي.
//
// ملاحظة صادقة: العمليات اللسانية هنا تُنفَّذ كجداول في العتاد (ROM lookup)،
// لأن المعنى في العتاد = قراءة من ذاكرة/جدول، لا نص عربي.

module lsn_core (
    input  wire        clk,
    input  wire        reset,
    output reg  [7:0]  creg,      // سجل المفهوم (المفهوم الحالي)
    output reg  [7:0]  acc,       // المراكم
    output reg  [11:0] pc,        // عداد البرنامج
    output reg         halted,    // علامة التوقف
    input  wire [7:0]  io_in,     // منفذ إدخال (لوحة/فأرة مستقبلاً)
    output reg  [7:0]  io_out     // منفذ إخراج (شاشة مستقبلاً)
);

  // ---- تعليمات العتاد (opcodes) ----
  localparam OP_HALT   = 4'h0;  // توقف
  localparam OP_LI     = 4'h1;  // تحميل فوري: CREG = operand
  localparam OP_LOAD   = 4'h2;  // حمل من الذاكرة: CREG = DMEM[operand]
  localparam OP_STORE  = 4'h3;  // خزّن: DMEM[operand] = CREG
  localparam OP_DERIVE = 4'h4;  // اشتقاق: CREG = جذر(CREG)
  localparam OP_MEAN   = 4'h5;  // معنى: CREG = معنى(CREG)
  localparam OP_JUMP   = 4'h6;  // اقفز: PC = operand
  localparam OP_JZ     = 4'h7;  // اقفز إن كان CREG = 0
  localparam OP_READ   = 4'h8;  // اقرأ: CREG = منفذ الإدخال
  localparam OP_WRITE  = 4'h9;  // اكتب: منفذ الإخراج = CREG

  // ---- الذاكرات ----
  reg [15:0] imem [0:255];  // ذاكرة التعليمات (ROM)
  reg [7:0]  dmem [0:255];  // ذاكرة المفاهيم (RAM)

  wire [15:0] instr  = imem[pc];
  wire [3:0]  opcode = instr[15:12];
  wire [11:0] operand = instr[11:0];

  // ---- الجداول الدلالية (المعجم في العتاد): مفهوم → جذر/معنى ----
  // تمثيل رقمي للعربية (كل مفهوم رقم ثابت):
  //   1 = سلطان، 2 = سلط (جذر)، 3 = القوة القاهرة
  //   4 = شجرة،  5 = شجر (جذر)،  6 = ذات الأغصان المتشابكة
  function [7:0] derive_table;
    input [7:0] c;
    begin
      case (c)
        8'd1: derive_table = 8'd2;   // سلطان ← سلط
        8'd4: derive_table = 8'd5;   // شجرة  ← شجر
        default: derive_table = c;
      endcase
    end
  endfunction

  function [7:0] mean_table;
    input [7:0] c;
    begin
      case (c)
        8'd1: mean_table = 8'd3;     // سلطان ← القوة القاهرة
        8'd4: mean_table = 8'd6;     // شجرة  ← ذات الأغصان المتشابكة
        default: mean_table = c;
      endcase
    end
  endfunction

  // ---- برنامج اختبار (يُحمَّل في ذاكرة التعليمات) ----
  // LI سلطان(1)؛ اشتقاق؛ خزّن→[10]؛ LI سلطان؛ معنى؛ خزّن→[11]؛ توقف
  initial begin
    imem[0] = {OP_LI,     12'd1};
    imem[1] = {OP_DERIVE, 12'd0};
    imem[2] = {OP_STORE,  12'd10};
    imem[3] = {OP_LI,     12'd1};
    imem[4] = {OP_MEAN,   12'd0};
    imem[5] = {OP_STORE,  12'd11};
    imem[6] = {OP_HALT,   12'd0};
  end

  // ---- دورة التنفيذ ----
  always @(posedge clk or posedge reset) begin
    if (reset) begin
      pc     <= 12'd0;
      creg   <= 8'd0;
      acc    <= 8'd0;
      io_out <= 8'd0;
      halted <= 1'b0;
    end else if (!halted) begin
      case (opcode)
        OP_HALT:   halted <= 1'b1;
        OP_LI:     creg <= operand[7:0];
        OP_LOAD:   creg <= dmem[operand];
        OP_STORE:  dmem[operand] <= creg;
        OP_DERIVE: creg <= derive_table(creg);
        OP_MEAN:   creg <= mean_table(creg);
        OP_JUMP:   pc <= operand;
        OP_JZ:     pc <= (creg == 8'd0) ? operand : (pc + 12'd1);
        OP_READ:   creg <= io_in;
        OP_WRITE:  io_out <= creg;
        default:   halted <= 1'b1;
      endcase
      if (opcode != OP_JUMP && opcode != OP_JZ)
        pc <= pc + 12'd1;
    end
  end

endmodule
