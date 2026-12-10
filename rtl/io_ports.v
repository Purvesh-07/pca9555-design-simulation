module io_ports(clk,
                cfg0,cfg1,
                out0,out1,
                p0,p1,
                pin0_s,pin1_s);

input wire clk;

input wire [7:0] cfg0,cfg1;
input wire [7:0] out0,out1;

inout wire [7:0] p0,p1;

output wire [7:0] pin0_s,pin1_s;

genvar i;

generate

    for(i=0;i<8;i=i+1)
    begin

        assign p0[i] = (cfg0[i]==1) ? 1'bz : out0[i];
        assign p1[i] = (cfg1[i]==1) ? 1'bz : out1[i];

    end

endgenerate

reg [7:0] p0_m,p0_q;
reg [7:0] p1_m,p1_q;

always @(posedge clk)
begin

    p0_m <= p0;
    p0_q <= p0_m;

    p1_m <= p1;
    p1_q <= p1_m;

end

assign pin0_s = p0_q;
assign pin1_s = p1_q;

endmodule
