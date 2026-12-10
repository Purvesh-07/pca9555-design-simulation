`timescale 1ns/1ps

module tb_pca9555;

parameter QTR = 625;

localparam [6:0] ADDR0 = 7'h20;
localparam [6:0] ADDR1 = 7'h25;

reg clk = 0;
reg rst_n;

reg scl_r;
reg sda_m_low;

tri1 sda;

assign sda = (sda_m_low == 1) ? 1'b0 : 1'bz;

always #5 clk = ~clk;

tri1 [7:0] p0,p1;
tri1 int_n;

reg [7:0] ext0_oe;
reg [7:0] ext0_val;

reg [7:0] ext1_oe;
reg [7:0] ext1_val;

genvar g;

generate

for(g=0;g<8;g=g+1)
begin : g_ext

    assign p0[g] = (ext0_oe[g] == 1) ? ext0_val[g] : 1'bz;
    assign p1[g] = (ext1_oe[g] == 1) ? ext1_val[g] : 1'bz;

end

endgenerate

tri1 [7:0] p0_b,p1_b;
tri1 int_n_b;

pca9555 dut0
(
    .clk(clk),
    .rst_n(rst_n),
    .scl(scl_r),
    .sda(sda),
    .addr(3'b000),
    .p0(p0),
    .p1(p1),
    .int_n(int_n)
);

pca9555 dut1
(
    .clk(clk),
    .rst_n(rst_n),
    .scl(scl_r),
    .sda(sda),
    .addr(3'b101),
    .p0(p0_b),
    .p1(p1_b),
    .int_n(int_n_b)
);

integer tests;
integer errors;

initial
begin
    tests = 0;
    errors = 0;
end

task check8;
input [8*44-1:0] name;
input [7:0] got;
input [7:0] exp;
begin

    tests = tests + 1;

    if(got === exp)
        $display("[PASS] %0s : %02h",name,got);

    else
    begin
        errors = errors + 1;
        $display("[FAIL] %0s : got %02h expected %02h",
                 name,got,exp);
    end

end
endtask

task check1;
input [8*44-1:0] name;
input got;
input exp;
begin

    tests = tests + 1;

    if(got === exp)
        $display("[PASS] %0s : %b",name,got);

    else
    begin
        errors = errors + 1;
        $display("[FAIL] %0s : got %b expected %b",
                 name,got,exp);
    end

end
endtask

task i2c_start;
begin

    sda_m_low = 0;
    #QTR;

    scl_r = 1;
    #QTR;

    sda_m_low = 1;
    #QTR;

    scl_r = 0;
    #QTR;

end
endtask

task i2c_stop;
begin

    sda_m_low = 1;
    #QTR;

    scl_r = 1;
    #QTR;

    sda_m_low = 0;
    #(2*QTR);

end
endtask

task i2c_write_byte;
input [7:0] b;
output ack;

integer i;

begin

    for(i=7;i>=0;i=i-1)
    begin

        sda_m_low = ~b[i];

        #QTR;
        scl_r = 1;

        #(2*QTR);
        scl_r = 0;

        #QTR;

    end

    sda_m_low = 0;

    #QTR;
    scl_r = 1;

    #QTR;
    ack = ~sda;

    #QTR;
    scl_r = 0;

    #QTR;

end
endtask

task i2c_read_byte;
input send_ack;
output [7:0] b;

integer i;

begin

    sda_m_low = 0;

    for(i=7;i>=0;i=i-1)
    begin

        #QTR;
        scl_r = 1;

        #QTR;
        b[i] = sda;

        #QTR;
        scl_r = 0;

        #QTR;

    end

    sda_m_low = send_ack;

    #QTR;
    scl_r = 1;

    #(2*QTR);
    scl_r = 0;

    #QTR;

    sda_m_low = 0;

end
endtask

task i2c_clock_zero_bits;
input integer n;

integer i;

begin

    for(i=0;i<n;i=i+1)
    begin

        sda_m_low = 1;

        #QTR;
        scl_r = 1;

        #(2*QTR);
        scl_r = 0;

        #QTR;

    end

    sda_m_low = 0;

end
endtask

reg [7:0] wbuf [0:15];
reg [7:0] rbuf [0:15];

reg last_addr_ack;

task write_burst;
input [6:0] a;
input [2:0] cmd;
input integer n;

integer k;
reg ack;

begin

    i2c_start;

    i2c_write_byte({a,1'b0},last_addr_ack);
    i2c_write_byte({5'b00000,cmd},ack);

    for(k=0;k<n;k=k+1)
        i2c_write_byte(wbuf[k],ack);

    i2c_stop;

end
endtask

task read_burst;
input [6:0] a;
input [2:0] cmd;
input integer n;

integer k;
reg ack;

begin

    i2c_start;

    i2c_write_byte({a,1'b0},last_addr_ack);
    i2c_write_byte({5'b00000,cmd},ack);

    i2c_start;

    i2c_write_byte({a,1'b1},ack);

    for(k=0;k<n;k=k+1)
        i2c_read_byte((k!=n-1),rbuf[k]);

    i2c_stop;

end
endtask

task read_current;
input [6:0] a;
input integer n;

integer k;
reg ack;

begin

    i2c_start;

    i2c_write_byte({a,1'b1},ack);

    for(k=0;k<n;k=k+1)
        i2c_read_byte((k!=n-1),rbuf[k]);

    i2c_stop;

end
endtask

task write_reg;
input [6:0] a;
input [2:0] cmd;
input [7:0] d;

begin

    wbuf[0] = d;

    write_burst(a,cmd,1);

end
endtask

task read_reg;
input [6:0] a;
input [2:0] cmd;
output [7:0] d;

begin

    read_burst(a,cmd,1);

    d = rbuf[0];

end
endtask

task do_reset;
begin

    ext0_oe = 8'h00;
    ext0_val = 8'h00;

    ext1_oe = 8'h00;
    ext1_val = 8'h00;

    scl_r = 1'b1;
    sda_m_low = 1'b0;

    rst_n = 1'b0;

    repeat(6)
        @(posedge clk);

    rst_n = 1'b1;

    repeat(6)
        @(posedge clk);

end
endtask
reg [7:0] rd;
integer r;

initial
begin

    $dumpfile("tb_pca9555.vcd");
    $dumpvars(0,tb_pca9555);

    rst_n = 0;
    scl_r = 1;
    sda_m_low = 0;

    ext0_oe = 0;
    ext0_val = 0;

    ext1_oe = 0;
    ext1_val = 0;

    #100;

    $display("TEST 1 : RESET DEFAULTS");

    do_reset;

    read_reg(ADDR0,3'd0,rd);
    check8("INPUT PORT0",rd,8'hFF);

    read_reg(ADDR0,3'd1,rd);
    check8("INPUT PORT1",rd,8'hFF);

    read_reg(ADDR0,3'd2,rd);
    check8("OUTPUT PORT0",rd,8'hFF);

    read_reg(ADDR0,3'd3,rd);
    check8("OUTPUT PORT1",rd,8'hFF);

    read_reg(ADDR0,3'd4,rd);
    check8("POLARITY PORT0",rd,8'h00);

    read_reg(ADDR0,3'd5,rd);
    check8("POLARITY PORT1",rd,8'h00);

    read_reg(ADDR0,3'd6,rd);
    check8("CONFIG PORT0",rd,8'hFF);

    read_reg(ADDR0,3'd7,rd);
    check8("CONFIG PORT1",rd,8'hFF);

    check1("INT HIGH AFTER RESET",int_n,1'b1);



    $display("TEST 2 : READ WRITE REGISTERS");

    do_reset;

    for(r=2;r<8;r=r+1)
    begin

        write_reg(ADDR0,r[2:0],8'hA5);
        read_reg(ADDR0,r[2:0],rd);

        check8("WRITE A5",rd,8'hA5);

        write_reg(ADDR0,r[2:0],8'h5A);
        read_reg(ADDR0,r[2:0],rd);

        check8("WRITE 5A",rd,8'h5A);

    end

    do_reset;

    write_reg(ADDR0,3'd0,8'h12);

    read_reg(ADDR0,3'd0,rd);

    check8("INPUT REG READ ONLY",
           rd,
           8'hFF);



    $display("TEST 3 : ADDRESS MATCHING");

    do_reset;

    i2c_start;
    i2c_write_byte({7'h21,1'b0},last_addr_ack);
    i2c_stop;

    check1("WRONG ADDRESS",
           last_addr_ack,
           1'b0);

    i2c_start;
    i2c_write_byte({7'h20,1'b0},last_addr_ack);
    i2c_stop;

    check1("ADDR0 ACK",
           last_addr_ack,
           1'b1);

    i2c_start;
    i2c_write_byte({7'h25,1'b0},last_addr_ack);
    i2c_stop;

    check1("ADDR1 ACK",
           last_addr_ack,
           1'b1);

    i2c_start;
    i2c_write_byte({7'h20,1'b1},last_addr_ack);

    i2c_read_byte(1'b0,rd);

    i2c_stop;

    check1("READ ADDRESS ACK",
           last_addr_ack,
           1'b1);



    $display("TEST 4 : OUTPUT PINS");

    do_reset;

    write_reg(ADDR0,3'd6,8'h00);
    write_reg(ADDR0,3'd7,8'h00);

    check8("PORT0 DEFAULT OUTPUT",
           p0,
           8'hFF);

    check8("PORT1 DEFAULT OUTPUT",
           p1,
           8'hFF);

    write_reg(ADDR0,3'd2,8'h3C);
    write_reg(ADDR0,3'd3,8'
    $display("TEST 7 : MIXED DIRECTION");

    do_reset;

    write_reg(ADDR0,3'd2,8'hAF);

    write_reg(ADDR0,3'd6,8'h0F);

    ext0_oe = 8'h0F;
    ext0_val = 8'h05;

    #200;

    check8("MIXED DIRECTION PINS",
           p0,
           8'hA5);

    read_reg(ADDR0,3'd0,rd);

    check8("INPUT REGISTER",
           rd,
           8'hA5);



    $display("TEST 8 : PORT TOGGLE");

    do_reset;

    wbuf[0] = 8'h11;
    wbuf[1] = 8'h22;
    wbuf[2] = 8'h33;

    write_burst(ADDR0,3'd2,3);

    read_reg(ADDR0,3'd2,rd);

    check8("OUTPUT0",
           rd,
           8'h33);

    read_reg(ADDR0,3'd3,rd);

    check8("OUTPUT1",
           rd,
           8'h22);

    read_burst(ADDR0,3'd2,3);

    check8("BURST BYTE0",
           rbuf[0],
           8'h33);

    check8("BURST BYTE1",
           rbuf[1],
           8'h22);

    check8("BURST BYTE2",
           rbuf[2],
           8'h33);

    read_burst(ADDR0,3'd3,2);

    check8("START PORT1 BYTE0",
           rbuf[0],
           8'h22);

    check8("START PORT1 BYTE1",
           rbuf[1],
           8'h33);

    wbuf[0] = 8'hF0;
    wbuf[1] = 8'h0F;

    write_burst(ADDR0,3'd6,2);

    read_burst(ADDR0,3'd6,2);

    check8("CONFIG0",
           rbuf[0],
           8'hF0);

    check8("CONFIG1",
           rbuf[1],
           8'h0F);



    $display("TEST 9 : INTERRUPT");

    do_reset;

    check1("INT HIGH",
           int_n,
           1'b1);

    ext0_oe = 8'h08;
    ext0_val = 8'h00;

    #200;

    check1("INT LOW",
           int_n,
           1'b0);

    read_reg(ADDR0,3'd1,rd);

    check1("PORT1 READ",
           int_n,
           1'b0);

    read_reg(ADDR0,3'd0,rd);

    check8("PORT0 VALUE",
           rd,
           8'hF7);

    check1("INT CLEARED",
           int_n,
           1'b1);

    ext0_oe = 8'h00;

    #200;

    check1("INT LOW AGAIN",
           int_n,
           1'b0);

    read_reg(ADDR0,3'd0,rd);

    check1("INT CLEAR AGAIN",
           int_n,
           1'b1);

    ext0_oe = 8'h08;

    #200;

    check1("CHANGE DETECT",
           int_n,
           1'b0);

    ext0_oe = 8'h00;

    #200;

    check1("AUTO CLEAR",
           int_n,
           1'b1);

    ext1_oe = 8'h80;
    ext1_val = 8'h00;

    #200;

    check1("PORT1 CHANGE",
           int_n,
           1'b0);

    read_reg(ADDR0,3'd0,rd);

    check1("PORT0 READ NO CLEAR",
           int_n,
           1'b0);

    read_reg(ADDR0,3'd1,rd);

    check1("PORT1 READ CLEAR",
           int_n,
           1'b1);

    do_reset;

    write_reg(ADDR0,3'd6,8'h00);

    write_reg(ADDR0,3'd2,8'h00);

    #200;

    check1("OUTPUT NO INT",
           int_n,
           1'b1);



    $display("TEST 10 : REPEATED START");

    do_reset;

    write_reg(ADDR0,3'd3,8'h77);

    read_reg(ADDR0,3'd3,rd);

    check8("OUTPUT1",
           rd,
           8'h77);

    i2c_start;

    i2c_write_byte({ADDR0,1'b0},
                   last_addr_ack);

    i2c_write_byte(8'h03,
                   last_addr_ack);

    i2c_stop;

    read_current(ADDR0,1);

    check8("CURRENT POINTER",
           rbuf[0],
           8'h77);



    $display("TEST 11 : TWO DEVICES");

    do_reset;

    write_reg(ADDR1,3'd6,8'h00);

    write_reg(ADDR1,3'd2,8'h5A);

    read_reg(ADDR1,3'd6,rd);

    check8("DUT1 CONFIG",
           rd,
           8'h00);

    read_reg(ADDR0,3'd6,rd);

    check8("DUT0 CONFIG",
           rd,
           8'hFF);

    read_reg(ADDR0,3'd2,rd);

    check8("DUT0 OUTPUT",
           rd,
           8'hFF);

    check8("DUT1 PINS",
           p0_b,
           8'h5A);

    check8("DUT0 PINS",
           p0,
           8'hFF);



    $display("TEST 12 : ABORT RECOVERY");

    do_reset;

    i2c_start;

    i2c_write_byte({ADDR0,1'b0},
                   last_addr_ack);

    i2c_write_byte(8'h02,
                   last_addr_ack);

    i2c_clock_zero_bits(4);

    i2c_stop;

    read_reg(ADDR0,3'd2,rd);

    check8("ABORTED WRITE",
           rd,
           8'hFF);

    i2c_start;

    i2c_write_byte({ADDR0,1'b0},
                   last_addr_ack);

    i2c_write_byte(8'h04,
                   last_addr_ack);

    i2c_stop;

    write_reg(ADDR0,3'd5,8'hC9);

    read_reg(ADDR0,3'd5,rd);

    check8("WRITE AFTER ABORT",
           rd,
           8'hC9);

    for(r=0;r<4;r=r+1)
    begin

        write_reg(ADDR0,
                  3'd3,
                  8'h10 + r[7:0]);

        read_reg(ADDR0,
                 3'd3,
                 rd);

        check8("BACK TO BACK",
               rd,
               8'h10 + r[7:0]);

    end

    $display("----------------------------------");

    if(errors == 0)
        $display("ALL TESTS PASSED %0d",tests);

    else
        $display("%0d FAILURES OF %0d",
                 errors,
                 tests);

    $display("----------------------------------");

    $finish;

end

initial
begin

    #60000000;

    $display("WATCHDOG TIMEOUT");

    $finish;

end

endmodule
