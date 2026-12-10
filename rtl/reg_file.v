module reg_file(clk,rst_n,
                wr_en,wr_addr,wr_data,
                rd_addr,rd_data,
                pin0,pin1,
                out0,out1,
                pol0,pol1,
                cfg0,cfg1);

input wire clk,rst_n;

input wire wr_en;
input wire [2:0] wr_addr;
input wire [7:0] wr_data;

input wire [2:0] rd_addr;
output reg [7:0] rd_data;

input wire [7:0] pin0,pin1;

output reg [7:0] out0,out1;
output reg [7:0] pol0,pol1;
output reg [7:0] cfg0,cfg1;

always @(posedge clk or negedge rst_n)
begin

    if(!rst_n)
    begin
        out0 <= 8'hFF;
        out1 <= 8'hFF;

        pol0 <= 8'h00;
        pol1 <= 8'h00;

        cfg0 <= 8'hFF;
        cfg1 <= 8'hFF;
    end

    else if(wr_en)
    begin

        case(wr_addr)

            3'd2 :
                out0 <= wr_data;

            3'd3 :
                out1 <= wr_data;

            3'd4 :
                pol0 <= wr_data;

            3'd5 :
                pol1 <= wr_data;

            3'd6 :
                cfg0 <= wr_data;

            3'd7 :
                cfg1 <= wr_data;

            default :
                begin
                end

        endcase

    end

end


always @(rd_addr or pin0 or pin1 or out0 or out1 or pol0 or pol1 or cfg0 or cfg1)
begin

    case(rd_addr)

        3'd0 :
            rd_data = pin0 ^ pol0;

        3'd1 :
            rd_data = pin1 ^ pol1;

        3'd2 :
            rd_data = out0;

        3'd3 :
            rd_data = out1;

        3'd4 :
            rd_data = pol0;

        3'd5 :
            rd_data = pol1;

        3'd6 :
            rd_data = cfg0;

        default :
            rd_data = cfg1;

    endcase

end

endmodule
