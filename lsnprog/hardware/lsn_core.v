// lsn_core.v — نواة معالج لسن العصبية (ISA العصبية مطابقة لـ isa.py).
//
// التعليمة = [opcode 4][operand 12] = 16 بت ثابت (نفس عرض الأساس الثابت).
// البدائيات العصبية: توقف/تفعيل/ربط/انتشار/استعلام/تعلّم/تضمين/سياق/صورة.
//
// ملاحظة صادقة: المفاهيم هنا أرقامٌ ثابتة (كما في isa.py)، والتنشيط والروابط
// ذاكرةٌ (RAM)، والمعنى = قراءة/تحديث ذاكرة — لا نص عربي داخل العتاد.
// «الانتشار» و«الاستعلام» عمليتان متعددتا الدورات (آلة حالات).

module lsn_core (
    input  wire        clk,
    input  wire        reset,
    output reg  [7:0]  creg,     // سجل المفهوم (المفهوم الحالي)
    output reg  [7:0]  acc,      // المراكم
    output reg  [7:0]  ctx,      // سجل السياق
    output reg  [11:0] pc,       // عداد البرنامج
    output reg         halted,   // علامة التوقف
    input  wire [7:0]  io_in,    // منفذ إدخال (محجوز)
    output reg  [7:0]  io_out    // منفذ إخراج (محجوز)
);

  // ---- ISA العصبية (مطابقة لـ isa.py) ----
  localparam OP_HALT      = 4'h0;  // توقف
  localparam OP_ACTIVATE  = 4'h1;  // تفعيل: تنشيط المفهوم +1
  localparam OP_LINK      = 4'h2;  // ربط: السجل ← المعامل
  localparam OP_PROPAGATE = 4'h3;  // انتشار: نشر التنشيط خطوة
  localparam OP_QUERY     = 4'h4;  // استعلام: إيجاد الأنشط
  localparam OP_LEARN     = 4'h5;  // تعلّم: رابط Hebbian (السياق ← المفهوم)
  localparam OP_EMBED     = 4'h6;  // تضمين: قراءة متجهة مبسّطة
  localparam OP_CONTEXT   = 4'h7;  // سياق: ضبط السياق
  localparam OP_REPRESENT = 4'h8;  // صورة: قراءة جار المفهوم

  // ---- آلة الحالات (الانتشار والاستعلام متعددتا الدورات) ----
  localparam S_EXEC  = 3'd0;
  localparam S_PROP0 = 3'd1;  // انتشار: تصفير المخزن الجديد
  localparam S_PROP1 = 3'd2;  // انتشار: تجميع الوارد
  localparam S_PROP2 = 3'd3;  // انتشار: إرجاع النتيجة
  localparam S_QUERY = 3'd4;  // استعلام: إيجاد الأنشط

  reg [2:0] state;

  // ---- الذاكرات ----
  reg [15:0] imem [0:255];  // ذاكرة التعليمات (ROM)
  reg [7:0]  dmem [0:255];  // تنشيط المفاهيم (RAM)
  reg [15:0] lmem [0:255];  // الروابط {src 8, dst 8}
  reg [7:0]  dnew [0:255];  // تنشيط جديد أثناء الانتشار
  reg [7:0]  link_count;    // عدد الروابط
  reg [7:0]  lp;            // مؤشر الحلقة
  integer    i;             // متغير حلقة التصفير

  wire [15:0] instr  = imem[pc];
  wire [3:0]  opcode = instr[15:12];
  wire [7:0]  operand = instr[7:0];

  always @(posedge clk or posedge reset) begin
    if (reset) begin
      pc         <= 12'd0;
      creg       <= 8'd0;
      acc        <= 8'd0;
      ctx        <= 8'd0;
      halted     <= 1'b0;
      link_count <= 8'd0;
      lp         <= 8'd0;
      state      <= S_EXEC;
      io_out     <= 8'd0;
    end else if (!halted) begin
      case (state)

        S_EXEC: begin
          case (opcode)
            OP_HALT: halted <= 1'b1;

            OP_ACTIVATE: begin
              creg <= operand;
              dmem[operand] <= dmem[operand] + 8'd1;
              pc <= pc + 12'd1;
            end

            OP_LINK: begin
              lmem[link_count] <= {creg, operand};
              link_count <= link_count + 8'd1;
              pc <= pc + 12'd1;
            end

            OP_CONTEXT: begin
              ctx <= operand;
              pc <= pc + 12'd1;
            end

            OP_LEARN: begin
              // رابط Hebbian: السياق ← المفهوم
              lmem[link_count] <= {ctx, operand};
              link_count <= link_count + 8'd1;
              creg <= operand;
              pc <= pc + 12'd1;
            end

            OP_EMBED: begin
              // التضمين المتجهي: في العتاد قراءة متجهة؛ هنا عرض مبسّط
              creg <= operand;
              acc <= dmem[operand];
              pc <= pc + 12'd1;
            end

            OP_REPRESENT: begin
              creg <= operand;
              if (link_count > 0 && lmem[0][15:8] == operand)
                acc <= lmem[0][7:0];   // أول جار
              else
                acc <= 8'd0;
              pc <= pc + 12'd1;
            end

            OP_PROPAGATE: begin
              lp <= 8'd0;
              state <= S_PROP0;
            end

            OP_QUERY: begin
              lp <= 8'd0;
              acc <= 8'd0;
              creg <= 8'd0;
              state <= S_QUERY;
            end

            default: halted <= 1'b1;
          endcase
        end

        S_PROP0: begin
          dnew[lp] <= 8'd0;
          if (lp == 8'd255) begin lp <= 8'd0; state <= S_PROP1; end
          else lp <= lp + 8'd1;
        end

        S_PROP1: begin
          if (lp < link_count) begin
            dnew[lmem[lp][7:0]] <= dnew[lmem[lp][7:0]] + dmem[lmem[lp][15:8]];
            lp <= lp + 8'd1;
          end else begin
            lp <= 8'd0;
            state <= S_PROP2;
          end
        end

        S_PROP2: begin
          dmem[lp] <= dnew[lp];
          if (lp == 8'd255) begin
            state <= S_EXEC;
            pc <= pc + 12'd1;
          end else
            lp <= lp + 8'd1;
        end

        S_QUERY: begin
          if (dmem[lp] > acc) begin
            acc <= dmem[lp];
            creg <= lp;
          end
          if (lp == 8'd255) begin
            state <= S_EXEC;
            pc <= pc + 12'd1;
          end else
            lp <= lp + 8'd1;
        end

      endcase
    end
  end

  // ---- تصفير الذاكرات وتحميل برنامج الاختبار (مفهوم 1 = روح، مفهوم 2 = ريح) ----
  initial begin
    for (i = 0; i < 256; i = i + 1) begin
      dmem[i] = 8'd0;
      dnew[i] = 8'd0;
      lmem[i] = 16'd0;
    end

    imem[0] = {OP_CONTEXT,  12'd1};  // سياق روح
    imem[1] = {OP_ACTIVATE, 12'd1};  // فعّل روح (dmem[1]=1)
    imem[2] = {OP_LEARN,    12'd2};  // تعلّم ريح (رابط روح→ريح)
    imem[3] = {OP_PROPAGATE, 12'd0}; // انتشار
    imem[4] = {OP_QUERY,    12'd0};  // استعلام
    imem[5] = {OP_HALT,     12'd0};  // توقف
  end

endmodule
