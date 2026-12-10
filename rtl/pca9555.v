module pca9555(clk,rst_n,
               scl,sda,
               addr,
               p0,p1,
               int_n);

input wire clk,rst_n;
input wire scl;

inout wire sda;

input wire [2:0] addr;

inout wire [7:0] p0,p1;

output wire int_n;

wire sda_s;
wire scl_rise;
wire scl_fall;
wire start_det;
wire stop_det;

wire sda_oe;
wire wr_en;
wire rd_strobe;

wire [2:0] wr_addr;
wire [2:0] rd_addr;
wire [2:0] rd_strobe_addr;

wire [7:0] wr_data;
wire [7:0] rd_data;

wire [7:0] out0,out1;
wire [7:0] pol0,pol1;
wire [7:0] cfg0,cfg1;

wire [7:0] pin0_s,pin1_s;

wire int_active;

i2c_front_end u_front
(
    .clk(clk),
    .rst_n(rst_n),

    .scl(scl),
    .sda(sda),

    .sda_s(sda_s),
    .scl_rise(scl_rise),
    .scl_fall(scl_fall),

    .start_det(start_det),
    .stop_det(stop_det)
);

i2c_slave u_slave
(
    .clk(clk),
    .rst_n(rst_n),

    .sda_s(sda_s),
    .scl_rise(scl_rise),
    .scl_fall(scl_fall),

    .start_det(start_det),
    .stop_det(stop_det),

    .dev_addr(addr),

    .sda_oe(sda_oe),

    .wr_en(wr_en),
    .wr_addr(wr_addr),
    .wr_data(wr_data),

    .rd_addr(rd_addr),
    .rd_data(rd_data),

    .rd_strobe(rd_strobe),
    .rd_strobe_addr(rd_strobe_addr)
);

reg_file u_regs
(
    .clk(clk),
    .rst_n(rst_n),

    .wr_en(wr_en),
    .wr_addr(wr_addr),
    .wr_data(wr_data),

    .rd_addr(rd_addr),
    .rd_data(rd_data),

    .pin0(pin0_s),
    .pin1(pin1_s),

    .out0(out0),
    .out1(out1),

    .pol0(pol0),
    .pol1(pol1),

    .cfg0(cfg0),
    .cfg1(cfg1)
);

io_ports u_io
(
    .clk(clk),

    .cfg0(cfg0),
    .cfg1(cfg1),

    .out0(out0),
    .out1(out1),

    .p0(p0),
    .p1(p1),

    .pin0_s(pin0_s),
    .pin1_s(pin1_s)
);

int_logic u_int
(
    .clk(clk),
    .rst_n(rst_n),

    .pin0(pin0_s),
    .pin1(pin1_s),

    .cfg0(cfg0),
    .cfg1(cfg1),

    .rd_strobe(rd_strobe),
    .rd_strobe_addr(rd_strobe_addr),

    .int_active(int_active)
);

assign sda = (sda_oe == 1) ? 1'b0 : 1'bz;

assign int_n = (int_active == 1) ? 1'b0 : 1'bz;

endmodule
