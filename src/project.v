/*
 * Copyright (c) 2024 CYFL
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_cyfl_mashmod (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  // Configurar uio[7:2] como salidas (1) y uio[1:0] como entradas (0)
  assign uio_oe = 8'b11111100;
  assign uio_out[1:0] = 2'b00;

  // Invertir rst_n (activo en bajo) para el reset interno (activo en alto)
  wire reset = ~rst_n;

  // Cables internos para conectar mashMOD
  wire [7:0] E_out_w;
  wire [2:0] y_out_w;
  wire a_w, b_w, c_w;

  // Instancia de tu modulador
  mashMOD modulador (
      .x_in  (ui_in),
      .np    (uio_in[1:0]),
      .y_out (y_out_w),
      .E_out (E_out_w),
      .reset (reset),
      .clk   (clk),
      .a     (a_w),
      .b     (b_w),
      .c     (c_w)
  );

  // Asignación a las salidas físicas de Tiny Tapeout
  assign uo_out       = {E_out_w[1:0], c_w, b_w, a_w, y_out_w};
  assign uio_out[7:2] = E_out_w[7:2];

  // Evitar advertencias de señales sin usar
  wire _unused = &{ena, uio_in[7:2], 1'b0};

endmodule

// ============================================================================
// Módulos internos de tu diseño original
// ============================================================================

module mashMOD(x_in,np,y_out, E_out, reset, clk,a,b,c);

input [7:0] x_in;
input reset, clk;
input [1:0] np;
output a,b,c;
output [7:0] E_out;
output [2:0] y_out;

wire [7:0] x11, x12, x13;
wire n3, n4, n5, n6;
wire [1:0] n7, n8;
wire [2:0] ys;

accu8a acu1 (x_in, x11, n3, reset, clk); 
accu8 acu2 (x11, x12, n4, reset, clk);
accu8 acu3(x12, x13, n5, reset, clk);
reg1b  reg1b1 (n6, n5, reset, clk);
reg3b  reg3b1 (n8, n7, reset, clk);
add3 add3a (n7, n6, n5, n4);
add4 add4a (ys, n8, n7, n3);
add5 add5f (y_out,ys,np);
assign {E_out} = x13;
assign a=n3;
assign b=n4;
assign c=n5;
endmodule

module accu8a (x_in,s_out,carry_out,res, ck);
input [7:0] x_in;
input res, ck;
output [7:0] s_out;
output carry_out;
wire [7:0] n1;
wire [7:0] n2,x0;
wire n3,n0;
wire [2:0] n4;
MUX3r    Mux1(n0,n4);
fulladd8r add0(x0,x_in,n4);
fulladd9 add1 (n1, n3, x0, n2);
reg8b  reg1 (n2, n1, res, ck);
reg1b  reg2 (n0,n3,res,ck);
assign {s_out} = n1;
assign {carry_out} =n3;
endmodule

module MUX3r(sel, y_out);
input sel;
output [2:0] y_out;
reg [2:0] y_out;

always @ (sel) begin
case (sel)
1'b1 : y_out <= 3'b000;
1'b0 : y_out <= 3'b101;
default : y_out <= 3'b101;
endcase
end
endmodule

module MUX3s(sel, y_out);
input sel;
output [2:0] y_out;
reg [2:0] y_out;

always @ (sel) begin
case (sel)
1'b0 : y_out <= 3'b000;
1'b1 : y_out <= 3'b101;
default : y_out <= 3'b000;
endcase
end
endmodule

module fulladd8r (sum, a, b);
output [7:0] sum;
input  [7:0] a;
input [2:0] b;
wire [7:0] inb;

assign inb={5'b00000,b};
assign sum=a+inb;
endmodule

module accu8 (x_in,s_out,carry_out,res, ck);
input [7:0] x_in;
input res, ck;
output [7:0] s_out;
output carry_out;
wire [7:0] n1;
wire [7:0] n2,x0;
wire n3,n0;
wire [2:0] n4;
MUX3s    Mux1(n0,n4);
fulladd8r add0(x0,x_in,n4);
fulladd9 add1 (n1, n3, x0, n2);
reg8b  reg1 (n2, n1, res, ck);
reg1b  reg2 (n0,n3,res,ck);
assign {s_out} = n1;
assign {carry_out} =n3;
endmodule

module fulladd9 (sum, c_out, a, b);
output [7:0] sum;
output c_out;
input [7:0] a, b;
assign {c_out, sum} = a + b;
endmodule

module reg8b (q, d, reset, clk);
input [7:0] d;
input reset, clk;
output [7:0] q;
reg [7:0] q;
always @( posedge clk or posedge reset)
begin
if (reset==1'b1)
begin
        q <= 8'b00000000;
        end
        else
                q <= d;
                end
endmodule

module reg1b (q, d, r, ck1);
input d;
input r, ck1;
output q;
reg  q;
always @( posedge ck1 or posedge r)
begin
if (r==1'b1)
begin
        q<=1'b0;
end
else
        q <= d;
end
endmodule

module reg3b (q3, d3, reset3, clk3);
input [1:0] d3;
input reset3, clk3;
output [1:0] q3;
reg [1:0] q3;
always @( posedge clk3 or posedge reset3)
begin
if (reset3==1'b1)
begin
   q3 <= 2'b00;
end
else
        q3 <= d3;
end
endmodule

module add3 (s1, ina, c0, c1);
output [1:0] s1;
input ina, c0, c1;
wire [1:0] temporal;
wire [1:0] in3a, in3b, in3c;
assign in3a={1'b0,ina};
assign in3b={1'b0,c0};
assign in3c={1'b0,c1};

assign temporal=(in3b-in3a)+in3c;
assign s1 = temporal;
endmodule

module add4 (s2, inb, c3, c4);
output [2:0] s2;
input [1:0] inb, c3;
input  c4;
wire [2:0] temporal2;
wire [2:0] in4a, in4b, in4c;
assign in4a={1'b0,inb};
assign in4b={1'b0,c3};
assign in4c={2'b00,c4};

assign temporal2=(in4b-in4a)+in4c;
assign s2 = temporal2;
endmodule

module add5 (s3,inc, c5);
input [2:0] inc;
input [1:0] c5;
output [3:0] s3;
wire [3:0] temporal3;
wire [3:0] in5a, in5b;
assign in5a={1'b0,inc};
assign in5b={2'b00,c5};

assign temporal3=in5a+in5b;
assign s3=temporal3;

endmodule
