module int_logic(clk,rst_n,
                 pin0,pin1,
                 cfg0,cfg1,
                 rd_strobe,
                 rd_strobe_addr,
                 int_active);

input wire clk,rst_n;

input wire [7:0] pin0,pin1;
input wire [7:0] cfg0,cfg1;

input wire rd_strobe;
input wire [2:0] rd_strobe_addr;

output wire int_active;

reg [7:0] snap0,snap1;

wire [7:0] diff0,diff1;
wire clr0,clr1;

assign diff0 = (pin0 ^ snap0) & cfg0;
assign diff1 = (pin1 ^ snap1) & cfg1;

assign int_active = (|diff0) | (|diff1);

assign clr0 = rd_strobe & (rd_strobe_addr == 3'd0);
assign clr1 = rd_strobe & (rd_strobe_addr == 3'd1);

always @(posedge clk)
begin

    if(!rst_n)
    begin
        snap0 <= pin0;
        snap1 <= pin1;
    end

    else
    begin

        if(clr0)
            snap0 <= pin0;
        else
            snap0 <= (snap0 & cfg0) | (pin0 & ~cfg0);

        if(clr1)
            snap1 <= pin1;
        else
            snap1 <= (snap1 & cfg1) | (pin1 & ~cfg1);

    end

end

endmodule
